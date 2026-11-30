import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:glacier/core/utils/app_settings.dart';
import 'package:glacier/main.dart';
import 'package:glacier/models/favorite_models.dart';
import 'package:glacier/pages.dart';

void main() {
  testWidgets('pinch adjusts browsing grids only when enabled', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final directory = Directory.systemTemp.createTempSync('glacier-grid-test');
    addTearDown(() => directory.deleteSync(recursive: true));
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    messenger.setMockMethodCallHandler(
        pathProvider, (_) async => directory.path);
    addTearDown(() => messenger.setMockMethodCallHandler(pathProvider, null));
    for (var i = 0; i < 25; i++) {
      File('${directory.path}/entry-$i.txt').createSync();
    }
    final favorites = List.generate(
      45,
      (i) => FavoriteCollection(
        id: 'fav-$i',
        name: 'Collection $i',
        sources: i == 0 ? [directory.path] : [],
        layer1: LayerSettings(viewMode: ViewMode.grid),
        layer2: LayerSettings(viewMode: ViewMode.list),
      ),
    );
    SharedPreferences.setMockInitialValues({
      'favorite_collections_v2': jsonEncode(favorites),
      'glacier_settings_auto_update_check_enabled': false,
    });
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final scrollView = find.byType(CustomScrollView);
    final title = find.text('收藏夹');
    final search = find.byTooltip('展开搜索');
    void expectTitleInToolbar(double fontSize) {
      expect(title, findsOneWidget);
      expect(find.descendant(of: scrollView, matching: title), findsNothing);
      expect(tester.widget<Text>(title).style!.fontSize, fontSize);
      expect(
          tester.getCenter(title).dy, closeTo(tester.getCenter(search).dy, 1));
    }

    expectTitleInToolbar(21);

    int columns() {
      final grid = tester.widget<SliverGrid>(find.byType(SliverGrid).last);
      final layout =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      return layout.crossAxisCount;
    }

    Future<void> pinch({bool spread = false}) async {
      final left = await tester.startGesture(const Offset(95, 300));
      final right = await tester.startGesture(const Offset(265, 300));
      final delta = Offset(spread ? -25 : 25, 0);
      await left.moveBy(delta);
      await right.moveBy(-delta);
      await left.up();
      await right.up();
      await tester.pumpAndSettle();
    }

    expect(await AppSettings.getGridPinchEnabled(), isFalse);
    expect(columns(), 2);
    await pinch();
    expect(columns(), 2);

    await AppSettings.setGridPinchEnabled(true);
    await tester.tap(find.byTooltip('更多'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('刷新'));
    await tester.pumpAndSettle();
    await pinch();
    expect(columns(), 3);
    await pinch();
    expect(columns(), 4);
    expect(await AppSettings.getFavoritesGridColumns(), 4);
    await pinch(spread: true);
    expect(columns(), 3);
    await pinch();
    expect(columns(), 4);

    final controller = tester.widget<CustomScrollView>(scrollView).controller!;
    await tester.drag(scrollView, const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(60));

    await tester.tap(find.text('列表'));
    await tester.pumpAndSettle();
    expect(find.byType(Divider), findsWidgets);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -220));
    await tester.pumpAndSettle();
    expectTitleInToolbar(17);

    await tester.tap(find.text('卡片'));
    await tester.pumpAndSettle();
    expect(columns(), 4);
    await tester.tap(find.text('Collection 0'));
    await tester.pump();
    await tester.runAsync(() async {
      for (var attempt = 0; attempt < 40; attempt++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump(const Duration(milliseconds: 20));
        if (find.byType(SliverGrid).evaluate().isNotEmpty &&
            find.text('entry-0.txt').evaluate().isNotEmpty) {
          break;
        }
      }
    });
    await tester.pumpAndSettle();
    expect(find.byType(FolderDetailPage), findsOneWidget);
    expect(columns(), 2);
    await pinch();
    expect(columns(), 3);
    await pinch();
    expect(columns(), 4);
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    final saved =
        jsonDecode(prefs.getString('favorite_collections_v2')!) as List;
    expect(saved.first['l1']['gridColumns'], 4);
    expect(tester.takeException(), isNull);
  });
}
