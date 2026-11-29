import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'http_client_factory.dart';

/// GitHub Release 中描述的一个可安装版本。
class AppRelease {
  final String tag;
  final int buildNumber;
  final String notes;
  final String apkName;
  final String apkUrl;
  final int apkSize;
  final String? apkSha256;

  const AppRelease({
    required this.tag,
    required this.buildNumber,
    required this.notes,
    required this.apkName,
    required this.apkUrl,
    required this.apkSize,
    required this.apkSha256,
  });
}

class AppUpdateCancelled implements Exception {
  const AppUpdateCancelled();
}

/// 通过 GitHub Releases 检查、下载并安装新版本。
class AppUpdater {
  AppUpdater._();

  static const String _latestReleaseUrl =
      'https://api.github.com/repos/HlONGlin/Glacier/releases/latest';
  static const MethodChannel _channel = MethodChannel('glacier/updater');

  /// Release 说明里的“构建号 `2010`”对应应用的构建号，用它判断是否有新版本。
  static final RegExp _buildNumberPattern = RegExp(r'构建号\D{0,8}(\d+)');

  /// pubspec 中的构建号，不含拆分架构打包附加的偏移。
  static Future<int> currentBuildNumber() async {
    return (await _channel.invokeMethod<int>('buildNumber')) ?? 0;
  }

  /// 返回最新 Release，找不到可安装的 APK 或构建号时返回 null。
  static Future<AppRelease?> fetchLatest() async {
    final client = HttpClientFactory.createForeground();
    try {
      final request = await client.getUrl(Uri.parse(_latestReleaseUrl));
      request.headers.set('Accept', 'application/vnd.github+json');
      request.headers.set('User-Agent', 'Glacier-Updater');
      final response = await request.close().timeout(
            const Duration(seconds: 20),
          );
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      return _parseRelease(jsonDecode(body) as Map<String, dynamic>);
    } finally {
      client.close(force: true);
    }
  }

  static Future<AppRelease?> _parseRelease(Map<String, dynamic> json) async {
    final notes = (json['body'] as String?) ?? '';
    final buildMatch = _buildNumberPattern.firstMatch(notes);
    if (buildMatch == null) return null;

    final assets = ((json['assets'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .where((a) => ((a['name'] as String?) ?? '').endsWith('.apk'))
        .toList();
    if (assets.isEmpty) return null;

    final asset = await _pickAssetForDevice(assets);
    final digest = (asset['digest'] as String?) ?? '';
    return AppRelease(
      tag: (json['tag_name'] as String?) ?? '',
      buildNumber: int.parse(buildMatch.group(1)!),
      notes: notes,
      apkName: asset['name'] as String,
      apkUrl: asset['browser_download_url'] as String,
      apkSize: (asset['size'] as num?)?.toInt() ?? 0,
      apkSha256: digest.startsWith('sha256:') ? digest.substring(7) : null,
    );
  }

  /// 优先选择与设备架构匹配的拆分 APK，没有匹配项时使用第一个 APK。
  static Future<Map<String, dynamic>> _pickAssetForDevice(
    List<Map<String, dynamic>> assets,
  ) async {
    final abis = await _channel.invokeListMethod<String>('supportedAbis');
    for (final abi in abis ?? const <String>[]) {
      for (final asset in assets) {
        if ((asset['name'] as String).contains(abi)) return asset;
      }
    }
    return assets.first;
  }

  /// 下载 APK 到缓存目录并校验 SHA-256，返回本地文件。
  static Future<File> download(
    AppRelease release, {
    required void Function(double progress) onProgress,
    required bool Function() isCancelled,
  }) async {
    final cacheDir = await getTemporaryDirectory();
    final updateDir = Directory('${cacheDir.path}/glacier_update');
    if (await updateDir.exists()) await updateDir.delete(recursive: true);
    await updateDir.create(recursive: true);
    final file = File('${updateDir.path}/${release.apkName}');

    final client = HttpClientFactory.createForeground();
    try {
      final request = await client.getUrl(Uri.parse(release.apkUrl));
      request.headers.set('User-Agent', 'Glacier-Updater');
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final total =
          response.contentLength > 0 ? response.contentLength : release.apkSize;
      final sink = file.openWrite();
      var received = 0;
      try {
        await for (final chunk in response) {
          if (isCancelled()) throw const AppUpdateCancelled();
          sink.add(chunk);
          received += chunk.length;
          if (total > 0) onProgress(received / total);
        }
      } finally {
        await sink.close();
      }
    } catch (_) {
      if (await file.exists()) await file.delete();
      rethrow;
    } finally {
      client.close(force: true);
    }

    final expectedSha256 = release.apkSha256;
    if (expectedSha256 != null) {
      final actual = (await sha256.bind(file.openRead()).first).toString();
      if (actual.toLowerCase() != expectedSha256.toLowerCase()) {
        await file.delete();
        throw const FormatException('安装包校验失败');
      }
    }
    return file;
  }

  /// 调起系统安装器。返回 `needs_permission` 表示需要先允许安装未知应用。
  static Future<String> install(File apk) async {
    final result = await _channel.invokeMethod<String>(
      'installApk',
      {'path': apk.path},
    );
    return result ?? 'started';
  }
}
