import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:glacier/models/favorite_models.dart';
import 'package:glacier/pages.dart';
import 'package:glacier/tag.dart';
import 'package:glacier/tag/tag_models.dart';

void main() {
  testWidgets('favorite gallery keeps sorting, context and compact filters',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(760, 760);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sandbox = Directory.systemTemp.createTempSync('glacier-gallery-test');
    addTearDown(() => sandbox.deleteSync(recursive: true));
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    messenger.setMockMethodCallHandler(pathProvider, (_) async => sandbox.path);
    addTearDown(() => messenger.setMockMethodCallHandler(pathProvider, null));
    final root = Directory(p.join(sandbox.path, 'source'))..createSync();
    final parent = Directory(p.join(root.path, 'Alpha'))..createSync();
    Directory(p.join(root.path, 'Beta')).createSync();
    Directory(p.join(parent.path, 'Nested')).createSync();
    final taggedFile = File(p.join(root.path, 'cover-1.txt'))..createSync();
    File(p.join(root.path, 'cover-2.txt')).createSync();
    SharedPreferences.setMockInitialValues({});
    const tagName = 'Reviewed';
    await tester.runAsync(() async {
      final store = TagStore.I;
      final tag = await store.createTag(tagName);
      await store.setTagsForTarget(
        TagTargetMeta(
          key: taggedFile.absolute.path,
          name: 'cover-1.txt',
          kind: TagKind.other,
          isWebDav: false,
          localPath: taggedFile.path,
        ),
        {tag.id},
      );
      addTearDown(() => store.deleteTag(tag.id));
    });

    await tester.pumpWidget(MaterialApp(
      home: FolderDetailPage(
        collection: FavoriteCollection(
          id: 'gallery-test',
          name: 'Trip',
          sources: [root.path],
          layer1: LayerSettings(viewMode: ViewMode.gallery, asc: true),
          layer2: LayerSettings(viewMode: ViewMode.gallery, asc: true),
        ),
      ),
    ));

    Future<void> waitFor(Finder finder) async {
      await tester.runAsync(() async {
        for (var attempt = 0; attempt < 50; attempt++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump(const Duration(milliseconds: 20));
          if (finder.evaluate().isNotEmpty) break;
        }
      });
      await tester.pumpAndSettle();
      expect(finder, findsOneWidget);
    }

    final alpha = find.text('Alpha');
    final beta = find.text('Beta');
    final first = find.text('cover-1.txt');
    final second = find.text('cover-2.txt');
    await waitFor(first);
    final title = find.text('Trip');
    final scrollView = find.byType(CustomScrollView);
    final back = find.byTooltip('返回');
    void expectTitleInToolbar(double fontSize) {
      expect(title, findsOneWidget);
      expect(find.descendant(of: scrollView, matching: title), findsNothing);
      expect(tester.widget<Text>(title).style!.fontSize, fontSize);
      expect(tester.getCenter(title).dy, closeTo(tester.getCenter(back).dy, 1));
    }

    expectTitleInToolbar(21);
    expect(find.byType(SliverVariedExtentList), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(2));
    expect(tester.getTopLeft(alpha).dy, lessThan(tester.getTopLeft(beta).dy));
    expect(tester.getTopLeft(beta).dy, lessThan(tester.getTopLeft(first).dy));
    expect(tester.getTopLeft(first).dy, tester.getTopLeft(second).dy);
    expect(tester.getTopLeft(first).dx, lessThan(tester.getTopLeft(second).dx));

    tester.view.physicalSize = const Size(760, 320);
    await tester.pumpAndSettle();
    await tester.drag(scrollView, const Offset(0, -110));
    await tester.pumpAndSettle();
    expectTitleInToolbar(17);
    tester.widget<CustomScrollView>(scrollView).controller!.jumpTo(0);
    tester.view.physicalSize = const Size(760, 760);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('升序，点击切换为降序'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(beta).dy, lessThan(tester.getTopLeft(alpha).dy));
    expect(find.byTooltip('降序，点击切换为升序'), findsOneWidget);

    await tester.tap(alpha);
    await waitFor(find.text('Nested'));
    expect(alpha, findsOneWidget);
    expect(find.text('Trip'), findsOneWidget);
    await tester.tap(find.text('Nested'));
    await waitFor(find.text('Trip › Alpha'));
    expect(find.text('Nested'), findsOneWidget);

    await tester.tap(find.byTooltip('返回'));
    await waitFor(find.text('Nested'));
    await tester.tap(find.byTooltip('返回'));
    await waitFor(first);

    tester.view.physicalSize = const Size(320, 700);
    await tester.pumpAndSettle();
    await tester.tap(find.text('标签'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tagName));
    await tester.pumpAndSettle();
    expect(find.text(tagName), findsOneWidget);
    expect(find.byIcon(Icons.sell), findsOneWidget);
    expect(find.text('标签筛选'), findsNothing);
    expect(alpha, findsNothing);
    expect(first, findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
