import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:glacier/emby.dart';
import 'package:glacier/emby/exclusive_ui.dart';

void main() {
  testWidgets('Emby home swipes through all three tabs in both directions',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(MaterialApp(
      home: EmbyExclusiveFavoritesPage(
        openFolder: (_, {required title, required source}) async {},
      ),
    ));
    await tester.pumpAndSettle();

    int selectedTab() =>
        tester.widget<GlassTabBar>(find.byType(GlassTabBar)).selectedIndex;

    expect(selectedTab(), 0);
    for (final (dx, expected) in [
      (-220.0, 1),
      (-220.0, 2),
      (-220.0, 2),
      (220.0, 1),
      (220.0, 0),
      (220.0, 0)
    ]) {
      await tester.timedDragFrom(const Offset(400, 200), Offset(dx, 0),
          const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(selectedTab(), expected);
    }
  });

  test('Emby favorite changes use the signed-in user and the server state',
      () async {
    const userId = '12345678-1234-1234-1234-1234567890ab';
    const itemId = '123';
    const token = 'test-token';
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final requests = <(String, String, String?)>[];
    var favorite = false;
    server.listen((request) async {
      requests.add((
        request.method,
        request.uri.path,
        request.headers.value('X-Emby-Token')
      ));
      final response = request.response;
      response.headers.contentType = ContentType.json;
      if (request.uri.path.endsWith('/FavoriteItems/$itemId')) {
        favorite = request.method == 'POST';
        response.write(jsonEncode({'IsFavorite': favorite}));
      } else if (request.uri.path.endsWith('/Items/$itemId')) {
        response.write(jsonEncode({
          'Id': itemId,
          'UserData': {'IsFavorite': favorite}
        }));
      } else {
        response.write('{}');
      }
      await response.close();
    });
    final account = EmbyAccount(
      id: 'favorite-test',
      name: 'Emby',
      serverUrl: 'http://127.0.0.1:${server.port}',
      username: 'tester',
      userId: userId,
      apiKey: token,
    );
    addTearDown(() => EmbyClient.clearAccountCaches(account.id));
    final client = EmbyClient(account);
    await HttpOverrides.runWithHttpOverrides(() async {
      expect(await client.isItemFavorite(itemId), isFalse);
      await client.setItemFavorite(itemId, true);
      expect(await client.isItemFavorite(itemId), isTrue);
      await client.setItemFavorite(itemId, false);
      expect(await client.isItemFavorite(itemId), isFalse);
    }, _LoopbackHttpOverrides());

    const path = '/emby/Users/$userId/FavoriteItems/$itemId';
    expect(requests.where((request) => request.$2 == path), [
      ('POST', path, token),
      ('DELETE', path, token),
    ]);
  });
}

class _LoopbackHttpOverrides extends HttpOverrides {}
