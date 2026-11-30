part of '../pages.dart';

class _FavoritesInteractiveCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final GestureTapDownCallback? onSecondaryTapDown;
  final VoidCallback? onLongPress;
  final BorderRadius borderRadius;

  const _FavoritesInteractiveCard({
    required this.child,
    required this.onTap,
    required this.onSecondaryTapDown,
    required this.onLongPress,
    required this.borderRadius,
  });

  @override
  State<_FavoritesInteractiveCard> createState() =>
      _FavoritesInteractiveCardState();
}

class _FavoritesInteractiveCardState extends State<_FavoritesInteractiveCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.987 : 1,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: InkWell(
        onTap: widget.onTap,
        onSecondaryTapDown: widget.onSecondaryTapDown,
        onLongPress: widget.onLongPress,
        onHighlightChanged: _setPressed,
        borderRadius: widget.borderRadius,
        splashColor: AppThemeColors.splash,
        highlightColor: AppThemeColors.highlight,
        child: widget.child,
      ),
    );
  }
}

Widget _fadeInFavoriteImage(Widget child, {Object? keySeed}) {
  return AnimatedSwitcher(
    duration: const Duration(milliseconds: 180),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeOutCubic,
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: child,
    ),
    child: KeyedSubtree(
      key: ValueKey(keySeed ?? child.runtimeType),
      child: child,
    ),
  );
}

Widget _animatedFavoriteFileImage(
  File file, {
  required Widget errorFallback,
  BoxFit fit = BoxFit.cover,
}) {
  return Image.file(
    file,
    fit: fit,
    gaplessPlayback: true,
    frameBuilder: (_, child, frame, wasSyncLoaded) {
      return AnimatedOpacity(
        opacity: frame == null && !wasSyncLoaded ? 0 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: child,
      );
    },
    errorBuilder: (_, __, ___) => errorFallback,
  );
}

/// =========================
/// FavoritesPage (Collections)
/// =========================
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  static const double _viewSwitcherExtent = 48;
  bool _loading = true;
  Object? _loadError;
  bool _reloading = false;
  List<FavoriteCollection> _list = [];
  bool _tagEnabled = true;
  String _favoritesQuery = '';
  bool _favoritesSearchExpanded = false;
  bool _favoritesGrid = true;
  bool _gridPinchEnabled = false;
  int? _gridColumns;
  final _scrollController = ScrollController();
  bool _autoEnteredLast = false;
  int _favoritesCoverWarmEpoch = 0;

  @override
  void initState() {
    super.initState();
    _reload();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) autoCheckForAppUpdate(context);
    });
  }

  Future<void> _reload() async {
    if (_reloading) return;
    _reloading = true;
    var tagEnabled = _tagEnabled;
    var gridPinchEnabled = _gridPinchEnabled;
    var gridColumns = _gridColumns;
    try {
      tagEnabled = await AppSettings.getTagEnabled();
      gridPinchEnabled = await AppSettings.getGridPinchEnabled();
      gridColumns = await AppSettings.getFavoritesGridColumns();
    } catch (_) {
      // ignore and keep current UI state
    }
    try {
      final list = await FavoriteStore.load();
      if (!mounted) return;
      setState(() {
        _list = list;
        _tagEnabled = tagEnabled;
        _gridPinchEnabled = gridPinchEnabled;
        _gridColumns = gridColumns;
        _loadError = null;
        _loading = false;
      });
      _primeFavoriteCollectionCovers(list);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _tagEnabled = tagEnabled;
        _loadError = e;
        _loading = false;
      });
      showAppToast(context, friendlyErrorMessage(e), error: true);
      return;
    } finally {
      _reloading = false;
    }

    if (!_autoEnteredLast) {
      _autoEnteredLast = true;
      await _tryAutoEnterLastFavorite();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  static List<String> _orderedCollectionSources(FavoriteCollection c) =>
      <String>[
        ...c.sources.where(isPageEmbySource),
        ...c.sources.where(isPageWebDavSource),
        ...c.sources.where(
          (s) => !isPageEmbySource(s) && !isPageWebDavSource(s),
        ),
      ];

  void _primeFavoriteCollectionCovers(List<FavoriteCollection> collections) {
    final epoch = ++_favoritesCoverWarmEpoch;
    final snapshot =
        List<FavoriteCollection>.from(collections, growable: false);
    unawaited(() async {
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (!mounted || epoch != _favoritesCoverWarmEpoch) return;
      final visible = min(snapshot.length, _favoritesGrid ? 8 : 6);
      for (var i = 0; i < visible; i++) {
        final orderedSources = _orderedCollectionSources(snapshot[i]);
        if (orderedSources.isEmpty) continue;
        unawaited(_resolveSharedPreview(orderedSources, highPriority: true));
      }
    }());
  }

  Future<void> _openEmbyOnlyFavorites({
    bool refreshOnReturn = true,
    Set<String>? scopedAccountIds,
  }) async {
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EmbyExclusiveFavoritesPage(
          accountIds: scopedAccountIds,
          openFolder: (ctx, {required title, required source}) {
            return openTagSourceAsFolder(ctx, title: title, source: source);
          },
          openSettings: (ctx) {
            return Navigator.push(
              ctx,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            );
          },
        ),
      ),
    );
    if (!refreshOnReturn || !mounted) return;
    await _reload();
  }

  Future<void> _tryAutoEnterLastFavorite() async {
    try {
      final enabled = await AppSettings.getAutoEnterLastFavorite();
      if (!enabled) return;

      final lastId = await AppSettings.getLastFavoriteId();
      if (lastId == null) return;

      final idx = _list.indexWhere((e) => e.id == lastId);
      if (idx < 0) return;

      if (!mounted) return;
      final c = _list[idx];
      if (await _tryOpenCollectionWithEmbyUi(c)) {
        return;
      }
      if (!mounted) return;
      final updated = await Navigator.push<FavoriteCollection>(
        context,
        MaterialPageRoute(
            builder: (_) => FolderDetailPage(collection: c.copy())),
      );
      if (updated == null) return;
      final uIdx = _list.indexWhere((e) => e.id == updated.id);
      if (uIdx >= 0) {
        setState(() => _list[uIdx] = updated);
        await _save();
      }
    } catch (e) {
      debugPrint('auto enter last favorite failed: $e');
    }
  }

  Future<void> _save() => FavoriteStore.save(_list);

  List<FavoriteCollection> _filteredCollections() {
    final query = _favoritesQuery.trim().toLowerCase();
    final out = _list.where((c) {
      if (query.isEmpty) return true;
      return c.name.toLowerCase().contains(query);
    }).toList();

    out.sort((a, b) {
      final byName = compareNaturalText(a.name.trim(), b.name.trim());
      if (byName != 0) return byName;
      return a.id.compareTo(b.id);
    });
    return out;
  }

  Future<void> _openCollection(FavoriteCollection c) async {
    final live = _list.firstWhere(
      (e) => e.id == c.id,
      orElse: () => c,
    );

    await AppSettings.setLastFavoriteId(live.id);

    if (await _tryOpenCollectionWithEmbyUi(live)) {
      return;
    }

    final embySources =
        live.sources.where(isPageEmbySource).toList(growable: false);
    if (embySources.isNotEmpty) {
      unawaited(_resolveSharedPreview(embySources, highPriority: true));
    }
    final defaultCollection = embySources.isNotEmpty
        ? (live.copy()..sources = embySources)
        : live.copy();

    if (!mounted) return;
    final updated = await Navigator.push<FavoriteCollection>(
      context,
      MaterialPageRoute(
        builder: (_) => FolderDetailPage(collection: defaultCollection),
      ),
    );
    if (updated == null) return;
    final idx = _list.indexWhere((e) => e.id == updated.id);
    if (idx >= 0) {
      setState(() => _list[idx] = updated);
      await _save();
    }
  }

  Future<bool> _tryOpenCollectionWithEmbyUi(FavoriteCollection c) async {
    final onlyEmbySource =
        c.sources.isNotEmpty && c.sources.every(isPageEmbySource);

    final embyAccIds = c.sources
        .where(isPageEmbySource)
        .map(parsePageEmbySource)
        .whereType<EmbyPathSourceRef>()
        .map((r) => r.accountId.trim())
        .where((id) => id.isNotEmpty && id.toLowerCase() != 'all')
        .toSet();
    if (onlyEmbySource) {
      try {
        final enabled = await AppSettings.getEmbyExclusiveFavoritesUiEnabled();
        if (enabled) {
          if (!mounted) return false;
          await _openEmbyOnlyFavorites(
            scopedAccountIds: embyAccIds.isEmpty ? null : embyAccIds,
          );
          return true;
        }
      } catch (_) {}
    }

    return false;
  }

  Future<void> _newCollection() async {
    final name = await _textInput(context,
        title: '新建收藏夹', hint: '输入收藏夹名称', initial: '新收藏夹');
    if (name == null) return;
    final random = Random.secure();
    String id;
    do {
      final now = DateTime.now().microsecondsSinceEpoch;
      final suffix = random.nextInt(1 << 32).toRadixString(16);
      id = '${now}_$suffix';
    } while (_list.any((e) => e.id == id));
    setState(() {
      _list.add(
        FavoriteCollection(
          id: id,
          name: name.trim().isEmpty ? '新收藏夹' : name.trim(),
          sources: [],
          coverPath: null,
          layer1: LayerSettings(
              viewMode: ViewMode.gallery, sortKey: SortKey.name, asc: true),
          layer2: LayerSettings(
              viewMode: ViewMode.list, sortKey: SortKey.name, asc: true),
        ),
      );
    });
    await _save();
  }

  Future<void> _rename(FavoriteCollection c) async {
    final name =
        await _textInput(context, title: '重命名', hint: '输入新名称', initial: c.name);
    if (name == null) return;
    final v = name.trim();
    if (v.isEmpty) return;
    setState(() => c.name = v);
    await _save();
  }

  Future<void> _delete(FavoriteCollection c) async {
    final ok = await _confirm(context,
        title: '删除收藏夹', message: '确定删除「${c.name}」吗？\n（仅删除配置，不会删除磁盘文件）');
    if (!ok) return;
    setState(() => _list.removeWhere((e) => e.id == c.id));
    await _save();
  }

  Future<void> _changeCover(FavoriteCollection c) async {
    final res = await FilePicker.platform.pickFiles(
      dialogTitle: '选择封面（图片或视频）',
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: [...kPageImageExts, ...kPageVideoExts]
          .map((e) => e.substring(1))
          .toList(),
    );
    if (res == null || res.files.isEmpty) return;
    final path = res.files.single.path;
    if (path == null) return;
    setState(() => c.coverPath = p.normalize(path));
    await _save();
  }

  Future<void> _clearCover(FavoriteCollection c) async {
    setState(() => c.coverPath = null);
    await _save();
  }

  Future<void> _edit(FavoriteCollection c) async {
    final updated = await _editSourcesDialog(context, c);
    if (updated == null) return;
    final idx = _list.indexWhere((e) => e.id == c.id);
    if (idx < 0) return;
    setState(() => _list[idx] = updated);
    await _save();
  }

  Future<void> _ctx(FavoriteCollection c, Offset pos) async {
    final a = await _ctxMenu<String>(context, pos, const [
      _CtxItem('edit', '编辑（管理来源）', Icons.edit_outlined),
      _CtxItem('rename', '重命名', Icons.drive_file_rename_outline),
      _CtxItem('cover', '更换封面', Icons.image_outlined),
      _CtxItem('clear', '清除自定义封面', Icons.layers_clear_outlined),
      _CtxItem('delete', '删除', Icons.delete_outline),
    ]);

    switch (a) {
      case 'edit':
        await _edit(c);
        break;
      case 'rename':
        await _rename(c);
        break;
      case 'cover':
        await _changeCover(c);
        break;
      case 'clear':
        await _clearCover(c);
        break;
      case 'delete':
        await _delete(c);
        break;
    }
  }

  Widget _buildFavoritesViewSwitcher() {
    return SizedBox(
      height: _viewSwitcherExtent,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: lg.GlassSegmentedControl(
          height: 36,
          segments: const [
            lg.GlassSegment(label: '卡片'),
            lg.GlassSegment(label: '列表'),
          ],
          selectedIndex: _favoritesGrid ? 0 : 1,
          onSegmentSelected: (index) {
            if (_favoritesGrid == (index == 0)) return;
            if (_scrollController.hasClients) _scrollController.jumpTo(0);
            setState(() => _favoritesGrid = index == 0);
          },
        ),
      ),
    );
  }

  Widget _buildFavoritesScrollView(List<FavoriteCollection> shown) {
    return AppViewport(
      child: LayoutBuilder(builder: (context, constraints) {
        const spacing = 12.0;
        final width = max(0.0, constraints.maxWidth - 2 * spacing);
        final columns =
            _gridColumns ?? _automaticGridColumns(width, 260, spacing);
        final content = CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            PinnedHeaderSliver(
              child: ColoredBox(
                color: AppThemeColors.bg,
                child: _buildFavoritesViewSwitcher(),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              sliver: _favoritesGrid
                  ? SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: spacing,
                        crossAxisSpacing: spacing,
                      ),
                      itemCount: shown.length,
                      itemBuilder: (_, index) {
                        final collection = shown[index];
                        return _CollectionCard(
                          key: ValueKey(collection.id),
                          c: collection,
                          onOpen: () => _openCollection(collection),
                          onSecondary: (position) => _ctx(collection, position),
                        );
                      },
                    )
                  : SliverList.builder(
                      itemCount: shown.length,
                      itemBuilder: (_, index) {
                        final collection = shown[index];
                        return _BrowseGroupedRow(
                          key: ValueKey(collection.id),
                          first: index == 0,
                          last: index == shown.length - 1,
                          builder: (radius) => _CollectionListTile(
                            c: collection,
                            borderRadius: radius,
                            onOpen: () => _openCollection(collection),
                            onSecondary: (position) =>
                                _ctx(collection, position),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
        if (!_favoritesGrid || !_gridPinchEnabled) return content;
        return _GridPinch(
          onStep: (step) {
            final current = _gridColumns ?? columns;
            final next =
                (current + step).clamp(_minGridColumns, _maxGridColumns);
            if (next == current) return;
            setState(() => _gridColumns = next);
            _keepGridRowVisible(
              _scrollController,
              headerExtent: _viewSwitcherExtent + 8,
              oldColumns: columns,
              newColumns: next,
              oldStride: _gridRowStride(width, columns, spacing, 1),
              newStride: _gridRowStride(width, next, spacing, 1),
            );
            unawaited(AppSettings.setFavoritesGridColumns(next));
          },
          child: content,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shown = _filteredCollections();
    final hasScrollableContent =
        !_loading && _loadError == null && shown.isNotEmpty;
    final hasFilterState = _favoritesQuery.trim().isNotEmpty;
    final backgroundGradient = AppThemeColors.backgroundGradient;
    final statusStyle = AppThemeColors.statusBarStyle;

    final activeTokens = <String>[
      if (_favoritesQuery.trim().isNotEmpty) '搜索: ${_favoritesQuery.trim()}',
    ];

    final body = _loading
        ? const AppLoadingState()
        : _loadError != null
            ? AppErrorState(
                title: '加载收藏夹失败',
                details: friendlyErrorMessage(_loadError!),
                onRetry: _reload,
              )
            : _list.isEmpty
                ? AppEmptyState(
                    title: '还没有收藏夹',
                    subtitle: '点击新建，创建你的第一个收藏夹',
                    icon: Icons.folder_open_outlined,
                    actionLabel: '新建收藏夹',
                    onAction: _newCollection,
                  )
                : shown.isEmpty
                    ? AppEmptyState(
                        title: '没有匹配结果',
                        subtitle: '尝试修改或清空搜索关键词',
                        icon: Icons.filter_alt_off_outlined,
                        actionLabel: '清空搜索',
                        onAction: () => setState(() {
                          _favoritesQuery = '';
                          _favoritesSearchExpanded = false;
                        }),
                      )
                    : RefreshIndicator(
                        onRefresh: _reload,
                        child: _buildFavoritesScrollView(shown),
                      );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusStyle,
      child: Scaffold(
        backgroundColor: AppThemeColors.bg,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: backgroundGradient,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _BrowseToolbarTitle(
                              '收藏夹',
                              collapseExtent: _viewSwitcherExtent,
                              controller: hasScrollableContent
                                  ? _scrollController
                                  : null,
                            ),
                          ),
                          IconButton(
                            tooltip: _favoritesSearchExpanded ||
                                    _favoritesQuery.trim().isNotEmpty
                                ? '收起搜索'
                                : '展开搜索',
                            onPressed: () => setState(() {
                              final showing = _favoritesSearchExpanded ||
                                  _favoritesQuery.trim().isNotEmpty;
                              if (showing) {
                                _favoritesQuery = '';
                                _favoritesSearchExpanded = false;
                              } else {
                                _favoritesSearchExpanded = true;
                              }
                            }),
                            icon: Icon(
                              _favoritesSearchExpanded ||
                                      _favoritesQuery.trim().isNotEmpty
                                  ? Icons.close
                                  : Icons.search,
                            ),
                          ),
                          IconButton(
                            tooltip: '新建收藏夹',
                            onPressed: _newCollection,
                            icon: const Icon(Icons.add),
                          ),
                          TopActionMenu<String>(
                            tooltip: '更多',
                            items: [
                              const TopActionMenuItem(
                                  value: 'history',
                                  icon: Icons.history,
                                  label: '历史记录'),
                              const TopActionMenuItem(
                                  value: 'settings',
                                  icon: Icons.settings_outlined,
                                  label: '设置'),
                              if (_tagEnabled)
                                const TopActionMenuItem(
                                    value: 'tags',
                                    icon: Icons.sell_outlined,
                                    label: '标签管理'),
                              const TopActionMenuItem(
                                  value: 'webdav',
                                  icon: Icons.cloud_outlined,
                                  label: 'WebDAV'),
                              const TopActionMenuItem(
                                  value: 'emby',
                                  icon: Icons.video_library_outlined,
                                  label: 'Emby'),
                              const TopActionMenuItem(
                                  value: 'refresh',
                                  icon: Icons.refresh,
                                  label: '刷新'),
                            ],
                            onSelected: (v) async {
                              switch (v) {
                                case 'history':
                                  await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => const HistoryPage()));
                                  break;
                                case 'settings':
                                  await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              const SettingsPage()));
                                  await _reload();
                                  break;
                                case 'tags':
                                  if (!mounted) return;
                                  await showAdaptivePanel<void>(
                                    context: context,
                                    barrierLabel: 'tag_manager',
                                    child: TagManagerPage(
                                      onOpenItem: (item) => openTagTarget(
                                        context,
                                        item,
                                        openFolder: openTagSourceAsFolder,
                                      ),
                                      onLocateItem: (item) => locateTagTarget(
                                        context,
                                        item,
                                        openFolder: openTagSourceAsFolder,
                                      ),
                                    ),
                                  );
                                  break;
                                case 'webdav':
                                  if (!mounted) return;
                                  await Navigator.push(
                                      context, WebDavPage.routeNoAnim());
                                  break;
                                case 'emby':
                                  if (!mounted) return;
                                  await _openEmbyPageWithUi(context);
                                  break;
                                case 'refresh':
                                  await _reload();
                                  break;
                              }
                            },
                          ),
                        ],
                      ),
                      if (_favoritesSearchExpanded ||
                          _favoritesQuery.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: TextField(
                            onChanged: (v) =>
                                setState(() => _favoritesQuery = v),
                            decoration: InputDecoration(
                              hintText: '搜索收藏夹',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _favoritesQuery.trim().isEmpty
                                  ? IconButton(
                                      tooltip: '收起',
                                      icon: const Icon(Icons.expand_less),
                                      onPressed: () => setState(() =>
                                          _favoritesSearchExpanded = false),
                                    )
                                  : IconButton(
                                      tooltip: '清空',
                                      icon: const Icon(Icons.close),
                                      onPressed: () =>
                                          setState(() => _favoritesQuery = ''),
                                    ),
                              fillColor: AppThemeColors.chipBackground,
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!hasScrollableContent) _buildFavoritesViewSwitcher(),
                if (hasFilterState)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Glass(
                      radius: 12,
                      blur: 12,
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '已生效: ${activeTokens.join('  ·  ')}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton(
                            onPressed: () => setState(() {
                              _favoritesQuery = '';
                              _favoritesSearchExpanded = false;
                            }),
                            child: const Text('清空'),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _collectionCover(FavoriteCollection c) {
  final custom = c.coverPath;
  if (custom != null && custom.trim().isNotEmpty && File(custom).existsSync()) {
    return isPageImagePath(custom)
        ? _fadeInFavoriteImage(
            _animatedFavoriteFileImage(
              File(custom),
              fit: BoxFit.cover,
              errorFallback: const _CoverPlaceholder(),
            ),
            keySeed: custom,
          )
        : (isPageVideoPath(custom)
            ? VideoThumbImage(videoPath: custom)
            : const _CoverPlaceholder());
  }

  final orderedSources = _FavoritesPageState._orderedCollectionSources(c);
  return _MultiSourcePreview(orderedSources);
}

String _collectionSubtitle(FavoriteCollection c) {
  if (c.sources.isEmpty) {
    return '未添加来源（长按或右上角菜单可编辑）';
  }
  return '来源总数: ${c.sources.length}';
}

class _CollectionCard extends StatelessWidget {
  final FavoriteCollection c;
  final VoidCallback onOpen;
  final void Function(Offset globalPos) onSecondary;

  const _CollectionCard(
      {super.key,
      required this.c,
      required this.onOpen,
      required this.onSecondary});

  @override
  Widget build(BuildContext context) {
    final subtitle = _collectionSubtitle(c);

    return _FavoritesInteractiveCard(
      onTap: onOpen,
      onSecondaryTapDown: (d) => onSecondary(d.globalPosition),
      onLongPress: () {
        final box = context.findRenderObject() as RenderBox?;
        final pos = box == null
            ? Offset.zero
            : box.localToGlobal(box.size.center(Offset.zero));
        onSecondary(pos);
      },
      borderRadius: BorderRadius.circular(20),
      child: Glass(
        radius: 20,
        blur: 0,
        padding: EdgeInsets.zero,
        child: LayoutBuilder(builder: (context, constraints) {
          final compact = constraints.maxWidth < 110;
          final inset = compact ? 6.0 : 12.0;
          return Stack(
            fit: StackFit.expand,
            children: [
              _collectionCover(c),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)],
                    stops: [0.48, 1],
                  ),
                ),
              ),
              Positioned(
                left: inset,
                right: inset,
                bottom: inset,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 12 : 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xDFFFFFFF),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: Builder(
                  builder: (btnCtx) => IconButton(
                    tooltip: '更多操作',
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(36),
                      padding: EdgeInsets.zero,
                      iconSize: compact ? 16 : 20,
                      backgroundColor: const Color(0x66000000),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.more_horiz),
                    onPressed: () {
                      final box = btnCtx.findRenderObject() as RenderBox?;
                      final pos = box == null
                          ? Offset.zero
                          : box.localToGlobal(Offset.zero);
                      onSecondary(pos);
                    },
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _CollectionListTile extends StatelessWidget {
  final FavoriteCollection c;
  final BorderRadius borderRadius;
  final VoidCallback onOpen;
  final void Function(Offset globalPos) onSecondary;

  const _CollectionListTile({
    required this.c,
    required this.borderRadius,
    required this.onOpen,
    required this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = _collectionSubtitle(c);
    return _FavoritesInteractiveCard(
      onTap: onOpen,
      onSecondaryTapDown: (d) => onSecondary(d.globalPosition),
      onLongPress: () {
        final box = context.findRenderObject() as RenderBox?;
        final pos = box == null
            ? Offset.zero
            : box.localToGlobal(box.size.center(Offset.zero));
        onSecondary(pos);
      },
      borderRadius: borderRadius,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 72,
                height: 72,
                child: _collectionCover(c),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            Builder(
              builder: (btnCtx) => IconButton(
                icon: const Icon(Icons.more_horiz),
                onPressed: () {
                  final box = btnCtx.findRenderObject() as RenderBox?;
                  final pos = box == null
                      ? Offset.zero
                      : box.localToGlobal(Offset.zero);
                  onSecondary(pos);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
