part of 'exclusive_ui.dart';

extension _EmbyExclusiveFolderPageUi on _EmbyExclusiveFolderPageState {
  /// Segmented strip that follows the page swipe continuously.
  ///
  /// The highlight pill and the label colours are driven by the pager's
  /// fractional `page`, so they move with the finger instead of jumping once
  /// the page settles.
  Widget _topTabStrip(
    List<_FolderTopTab> tabs,
    _FolderTopTab selectedTab,
    PageController pager,
  ) {
    final p = _palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.chipBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: _FollowingTabStrip(
        controller: pager,
        count: tabs.length,
        fallbackIndex: tabs.indexOf(selectedTab),
        pillColor: p.chipSelectedBg,
        labelBuilder: (i, t) => Semantics(
          button: true,
          selected: tabs[i] == selectedTab,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => _setTopTab(tabs[i]),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                EmbyExclusiveFolderHelpers.topTabLabel(tabs[i], _libraryKind),
                style: TextStyle(
                  color: Color.lerp(
                    p.text.withValues(alpha: 0.72),
                    p.text,
                    t,
                  ),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _sortMenuButton() {
    final p = _palette;
    return PopupMenuButton<_FolderSortKind>(
      tooltip: '排序',
      onSelected: _onSortSelected,
      color: p.chipBg,
      itemBuilder: (_) => [
        for (final v in _FolderSortKind.values)
          PopupMenuItem<_FolderSortKind>(
            value: v,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    EmbyExclusiveFolderHelpers.sortLabel(v),
                    style: TextStyle(color: p.text),
                  ),
                ),
                if (_sort == v)
                  Icon(
                    _sortAsc ? Icons.arrow_upward : Icons.arrow_downward,
                    color: p.text,
                    size: 16,
                  ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: p.chipBg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sort, color: p.text, size: 16),
            const SizedBox(width: 6),
            Text(
              EmbyExclusiveFolderHelpers.sortLabel(_sort),
              style: TextStyle(
                color: p.text,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              _sortAsc ? Icons.arrow_upward : Icons.arrow_downward,
              color: p.text,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerControls(
    List<_FolderTopTab> tabs,
    _FolderTopTab selectedTab,
    int count,
    PageController pager,
  ) {
    final p = _palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _topTabStrip(tabs, selectedTab, pager),
        const SizedBox(height: 10),
        Row(
          children: [
            _sortMenuButton(),
            const SizedBox(width: 8),
            if (_libraryKind != _LibraryKind.unknown) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: p.chipBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _libraryKindLabel(),
                  style: TextStyle(
                    color: p.sub,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            const Spacer(),
            Text(
              '共 $count 项',
              style: TextStyle(
                color: p.sub,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _cover(_UiItem item) {
    final p = _palette;
    final url = _effectiveCoverUrl(item);
    final isMovie = _isMovieItem(item) || _isMovieFolder(item);
    final token = widget.account.apiKey.trim();
    final headers =
        token.isEmpty ? null : <String, String>{'X-Emby-Token': token};
    final coverWidth = item.isImage ? 860 : (isMovie ? 620 : 560);
    final icon = _isSeriesFolder(item)
        ? Icons.live_tv_outlined
        : (isMovie
            ? Icons.movie_outlined
            : (item.isDir
                ? Icons.folder_open_rounded
                : (item.isImage
                    ? Icons.image_outlined
                    : Icons.video_file_outlined)));

    Widget emptyPlaceholder() {
      return ColoredBox(
        color: p.coverPlaceholderBg,
        child: Center(child: Icon(icon, color: p.sub)),
      );
    }

    Widget brokenPlaceholder() {
      return ColoredBox(
        color: p.coverPlaceholderBg,
        child: Center(child: Icon(Icons.broken_image_outlined, color: p.sub)),
      );
    }

    Widget buildDirSeed(String seedUrl) {
      return Image.network(
        seedUrl,
        headers: headers,
        fit: BoxFit.cover,
        cacheWidth: coverWidth,
        filterQuality: FilterQuality.low,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => emptyPlaceholder(),
      );
    }

    if (item.isDir) {
      if (url.isEmpty) return emptyPlaceholder();
      return buildDirSeed(url);
    }

    if (url.isEmpty) {
      return emptyPlaceholder();
    }
    return Image.network(
      url,
      headers: headers,
      fit: BoxFit.cover,
      cacheWidth: coverWidth,
      filterQuality: FilterQuality.low,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => brokenPlaceholder(),
    );
  }

  String _itemKindLabel(_UiItem item) {
    if (_isSeriesFolder(item)) return '剧集';
    if (_isMovieFolder(item)) return '电影';
    if (item.isDir) return '文件夹';
    if (item.isImage) return '图片';
    if (_isMovieItem(item)) return '电影';
    if (_libraryKind == _LibraryKind.series &&
        _embyTypeIsEpisode(item.item.type)) {
      return '剧集';
    }
    return '视频';
  }

  String _displayTitle(_UiItem item) {
    final raw = item.title.trim();
    if (!_isMovieFolder(item) && !_isMovieItem(item)) return raw;
    final stripped = raw.replaceAll(kMovieMetaTagBracketPattern, '');
    final compact = stripped.replaceAll(kMultiSpacePattern, ' ').trim();
    return compact.isEmpty ? raw : compact;
  }

  Future<bool> _canShowDeleteAction() async {
    if (!await AppSettings.getEmbyContentDeletionEnabled()) return false;
    return _client.canDeleteContent();
  }

  Future<void> _deleteEmbyItem(_UiItem item) async {
    final enabled = await AppSettings.getEmbyContentDeletionEnabled();
    if (!enabled || !await _client.canDeleteContent()) return;
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除 Emby 媒体？'),
        content: Text(item.isDir
            ? '将从服务器删除“${item.title}”文件夹及其中内容，此操作无法撤销。'
            : '将从服务器删除“${item.title}”，此操作无法撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _client.deleteItem(item.item.id);
      EmbyReadCoordinator.clearAccountCaches(widget.account.id);
      if (!mounted) return;
      showAppToast(context, '已从 Emby 服务器删除');
      await _reload(forceRefresh: true);
    } catch (error, stackTrace) {
      AppLogger.error('Emby item deletion failed',
          error: error, stackTrace: stackTrace, tag: 'emby');
      if (!mounted) return;
      final message = error is EmbyDeleteException && error.statusCode == 403
          ? 'Emby 服务器拒绝删除，当前账号可能没有此媒体的删除权限'
          : error is EmbyDeleteException && error.statusCode == 404
              ? '此媒体已不存在，请刷新目录'
              : '删除失败，请检查 Emby 连接后重试';
      showAppToast(context, message, error: true);
    }
  }

  Widget _buildTopTabGridTile(
    _UiItem item,
    List<_UiItem> shown, {
    required double coverAspect,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _openItem(item, pool: shown),
      onLongPress: embyNativeItemIsVideo(item.item)
          ? () => unawaited(_showVideoInfoOnLongPress(context, item, _palette))
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.all(7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: coverAspect,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _cover(item),
                    _itemBadgeOverlay(item),
                    _progressOverlay(item.item),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: FutureBuilder<bool>(
                        future: _canShowDeleteAction(),
                        builder: (context, snapshot) {
                          if (snapshot.data != true) {
                            return const SizedBox.shrink();
                          }
                          return PopupMenuButton<String>(
                            tooltip: '媒体操作',
                            icon: const Icon(Icons.more_vert),
                            color: _palette.panel,
                            onSelected: (value) {
                              if (value == 'delete') {
                                unawaited(_deleteEmbyItem(item));
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem<String>(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    const Icon(Icons.delete_outline, size: 20),
                                    const SizedBox(width: 10),
                                    Text('删除媒体',
                                        style: TextStyle(color: _palette.text)),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              _displayTitle(item),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _palette.text,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.16,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _itemKindLabel(item),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _palette.sub,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopTabContent(_FolderTopTab tab) {
    final shown = _displayItems(tab);
    return RefreshIndicator(
      onRefresh: _reload,
      child: CustomScrollView(
        key: PageStorageKey(tab),
        primary: false,
        cacheExtent: 1200,
        physics: _kEmbyScrollPhysics,
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          _buildTopTabSliverContent(tab, shown),
        ],
      ),
    );
  }

  Widget _buildTopTabSliverContent(_FolderTopTab tab, List<_UiItem> shown) {
    if (shown.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            '目录为空',
            style: TextStyle(color: _palette.sub),
          ),
        ),
      );
    }

    final coverAspect = _dominantCoverAspectCached(tab, shown);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.crossAxisExtent;
          final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
          final columns = _adaptiveGridColumns(
            width: width,
            coverAspectRatio: coverAspect,
            isTablet: isTablet,
          );
          final childAspect = _gridChildAspectRatio(
            maxWidth: width,
            columns: columns,
            coverAspectRatio: coverAspect,
          );
          return SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (_, i) => _buildTopTabGridTile(
                shown[i],
                shown,
                coverAspect: coverAspect,
              ),
              childCount: shown.length,
              addAutomaticKeepAlives: false,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 12,
              childAspectRatio: childAspect,
            ),
          );
        },
      ),
    );
  }
}

class _FolderTabPager extends StatefulWidget {
  const _FolderTabPager({
    super.key,
    required this.controller,
    required this.selectedIndex,
    required this.onSelected,
    required this.itemCount,
    required this.itemBuilder,
  });

  /// Owned by the page so the tab strip can follow it frame by frame.
  final PageController controller;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  State<_FolderTabPager> createState() => _FolderTabPagerState();
}

class _FolderTabPagerState extends State<_FolderTabPager> {
  PageController get _controller => widget.controller;

  @override
  void didUpdateWidget(covariant _FolderTabPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex == widget.selectedIndex ||
        !_controller.hasClients ||
        _controller.page == widget.selectedIndex) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(widget.selectedIndex);
      return;
    }
    unawaited(_controller.animateToPage(
      widget.selectedIndex,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollEndNotification>(
      onNotification: (notification) {
        if (notification.depth != 0 || notification.metrics is! PageMetrics) {
          return false;
        }
        // Scroll notifications can arrive during layout.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted ||
              !_controller.hasClients ||
              _controller.position.isScrollingNotifier.value) {
            return;
          }
          final index = _controller.page?.round();
          if (index != null && index != widget.selectedIndex) {
            widget.onSelected(index);
          }
        });
        return false;
      },
      child: PageView.builder(
        controller: _controller,
        physics: const ClampingScrollPhysics(),
        itemCount: widget.itemCount,
        itemBuilder: widget.itemBuilder,
      ),
    );
  }
}

/// A row of tab labels with a highlight pill that tracks [controller.page].
///
/// Labels have different widths, so each one reports its size after layout and
/// the pill interpolates left/width between the two neighbours around the
/// current fractional page. Rebuilds only the pill and label colours (through
/// [AnimatedBuilder]) while the page is moving.
class _FollowingTabStrip extends StatefulWidget {
  const _FollowingTabStrip({
    required this.controller,
    required this.count,
    required this.fallbackIndex,
    required this.pillColor,
    required this.labelBuilder,
  });

  final PageController controller;
  final int count;

  /// Used until the pager has attached and reports a page.
  final int fallbackIndex;
  final Color pillColor;

  /// Builds label [index]; `t` is 1 when it is fully selected, 0 when not.
  final Widget Function(int index, double t) labelBuilder;

  @override
  State<_FollowingTabStrip> createState() => _FollowingTabStripState();
}

class _FollowingTabStripState extends State<_FollowingTabStrip> {
  late List<GlobalKey> _keys = _makeKeys();
  List<Rect> _rects = const <Rect>[];

  List<GlobalKey> _makeKeys() =>
      List<GlobalKey>.generate(widget.count, (_) => GlobalKey());

  @override
  void didUpdateWidget(covariant _FollowingTabStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count) {
      _keys = _makeKeys();
      _rects = const <Rect>[];
    }
    _scheduleMeasure();
  }

  @override
  void initState() {
    super.initState();
    _scheduleMeasure();
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return;
      final next = <Rect>[];
      for (final k in _keys) {
        final rb = k.currentContext?.findRenderObject() as RenderBox?;
        if (rb == null || !rb.hasSize) return;
        final topLeft = rb.localToGlobal(Offset.zero, ancestor: box);
        next.add(topLeft & rb.size);
      }
      var changed = next.length != _rects.length;
      if (!changed) {
        for (var i = 0; i < next.length; i++) {
          if (next[i] != _rects[i]) {
            changed = true;
            break;
          }
        }
      }
      if (changed) setState(() => _rects = next);
    });
  }

  double _currentPage() {
    final c = widget.controller;
    if (c.hasClients && c.position.haveDimensions) {
      return (c.page ?? widget.fallbackIndex.toDouble())
          .clamp(0.0, (widget.count - 1).toDouble());
    }
    return widget.fallbackIndex.toDouble();
  }

  Rect? _pillRect(double page) {
    if (_rects.length != widget.count) return null;
    final lo = page.floor().clamp(0, widget.count - 1);
    final hi = page.ceil().clamp(0, widget.count - 1);
    final f = page - lo;
    return Rect.lerp(_rects[lo], _rects[hi], f);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final page = _currentPage();
        final pill = _pillRect(page);
        return Stack(
          children: [
            if (pill != null)
              Positioned(
                left: pill.left,
                top: pill.top,
                width: pill.width,
                height: pill.height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: widget.pillColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < widget.count; i++)
                  KeyedSubtree(
                    key: _keys[i],
                    child: widget.labelBuilder(
                      i,
                      (1 - (page - i).abs()).clamp(0.0, 1.0),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
