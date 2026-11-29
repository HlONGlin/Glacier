part of '../pages.dart';

/// 本次进程内自动检查只执行一次，避免返回首页时重复弹窗。
bool _autoUpdateChecked = false;

/// 启动后自动检查更新。设置里关闭自动检查后不会发起请求，也不会提示。
Future<void> autoCheckForAppUpdate(BuildContext context) async {
  if (_autoUpdateChecked) return;
  _autoUpdateChecked = true;
  if (!await AppSettings.getAutoUpdateCheckEnabled()) return;
  if (!context.mounted) return;
  await checkForAppUpdate(context, manual: false);
}

/// 检查更新。manual 为 true 时，已是最新版本或检查失败都会给出提示。
Future<void> checkForAppUpdate(
  BuildContext context, {
  required bool manual,
}) async {
  try {
    final results = await Future.wait<Object?>([
      AppUpdater.currentBuildNumber(),
      AppUpdater.fetchLatest(),
    ]);
    final currentBuild = results[0] as int;
    final release = results[1] as AppRelease?;
    if (!context.mounted) return;

    if (release == null || release.buildNumber <= currentBuild) {
      if (manual) showAppToast(context, '当前已是最新版本');
      return;
    }
    await _showUpdateDialog(context, release, offerDisableAutoCheck: !manual);
  } catch (e) {
    if (manual && context.mounted) {
      showAppToast(context, '检查更新失败：${friendlyErrorMessage(e)}', error: true);
    }
  }
}

String _releaseNotesSummary(String notes) {
  final end = notes.indexOf('### Android');
  final summary = end < 0 ? notes : notes.substring(0, end);
  return summary
      .split('\n')
      .where((line) => !line.startsWith('## '))
      .where((line) => !line.contains('构建号') && !line.contains('版本号'))
      .join('\n')
      .replaceAll('###', '')
      .replaceAll('`', '')
      .trim();
}

Future<void> _showUpdateDialog(
  BuildContext context,
  AppRelease release, {
  required bool offerDisableAutoCheck,
}) async {
  final notes = _releaseNotesSummary(release.notes);
  final sizeMb = (release.apkSize / 1024 / 1024).toStringAsFixed(1);
  var disableAutoCheck = false;

  final shouldUpdate = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: Text('发现新版本 ${release.tag}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('安装包大小 $sizeMb MB',
                  style: Theme.of(dialogContext).textTheme.bodySmall),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(notes),
              ],
              if (offerDisableAutoCheck) ...[
                const SizedBox(height: 6),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('不再自动提示更新'),
                  value: disableAutoCheck,
                  onChanged: (v) =>
                      setDialogState(() => disableAutoCheck = v ?? false),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('稍后'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('立即更新'),
          ),
        ],
      ),
    ),
  );

  if (disableAutoCheck) await AppSettings.setAutoUpdateCheckEnabled(false);
  if (shouldUpdate != true || !context.mounted) return;
  await _downloadAndInstall(context, release);
}

Future<void> _downloadAndInstall(
  BuildContext context,
  AppRelease release,
) async {
  final progress = ValueNotifier<double>(0);
  var cancelled = false;

  unawaited(showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: const Text('正在下载更新'),
      content: ValueListenableBuilder<double>(
        valueListenable: progress,
        builder: (_, value, __) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(value: value > 0 ? value : null),
            const SizedBox(height: 10),
            Text('${(value * 100).toStringAsFixed(0)}%'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            cancelled = true;
            Navigator.pop(dialogContext);
          },
          child: const Text('取消'),
        ),
      ],
    ),
  ));

  File? apk;
  Object? error;
  try {
    apk = await AppUpdater.download(
      release,
      onProgress: (value) => progress.value = value,
      isCancelled: () => cancelled,
    );
  } on AppUpdateCancelled {
    return;
  } catch (e) {
    error = e;
  }

  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pop();
  progress.dispose();
  if (apk == null) {
    showAppToast(context, '下载失败：${friendlyErrorMessage(error!)}', error: true);
    return;
  }

  final result = await AppUpdater.install(apk);
  if (result == 'needs_permission' && context.mounted) {
    showAppToast(context, '请允许 Glacier 安装未知应用，返回后再次点击更新');
  }
}
