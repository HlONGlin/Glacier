part of '../pages.dart';

const double _folderFilterBarHeight = 46;

class _FolderSkeletonBlock extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const _FolderSkeletonBlock({
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppThemeColors.skeletonGradient,
        ),
        border: Border.fromBorderSide(
          BorderSide(color: AppThemeColors.skeletonBorder),
        ),
      ),
    );
  }
}

class _FolderListSkeletonItem extends StatelessWidget {
  const _FolderListSkeletonItem();

  @override
  Widget build(BuildContext context) {
    return const Glass(
      radius: 18,
      blur: 0,
      padding: EdgeInsets.all(10),
      child: Row(
        children: [
          _FolderSkeletonBlock(width: 76, height: 76),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _FolderSkeletonBlock(width: 180, height: 16),
                SizedBox(height: 8),
                _FolderSkeletonBlock(width: 120, height: 12),
                SizedBox(height: 12),
                _FolderSkeletonBlock(width: 86, height: 26),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FolderGridSkeletonItem extends StatelessWidget {
  final bool wide;

  const _FolderGridSkeletonItem({this.wide = false});

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 18,
      blur: 0,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _FolderSkeletonBlock(
              width: double.infinity,
              height: double.infinity,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 10),
          _FolderSkeletonBlock(width: wide ? 170 : 110, height: 15),
          const SizedBox(height: 8),
          _FolderSkeletonBlock(width: wide ? 120 : 72, height: 11),
        ],
      ),
    );
  }
}

extension _FolderDetailToolbar on _FolderDetailPageState {
  void _toggleSearchUi(bool hasQuery) {
    final showing = _searchExpanded || hasQuery;
    if (showing) {
      _q = '';
      _searchExpanded = false;
      _clearScopeSearchState();
    } else {
      _searchExpanded = true;
    }
    _refreshFolderDetailState();
  }

  Future<void> _handleFolderMoreAction(String v) async {
    switch (v) {
      case 'search_scope':
        await _showSearchScopePanel();
        break;
      case 'history':
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HistoryPage()),
        );
        break;
      case 'settings':
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsPage()),
        );
        await _reloadDynamicSettings();
        break;
      case 'refresh':
        await _refresh();
        break;
      case 'add':
        await _addFilesHere();
        break;
      case 'tag_manager':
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
        await Navigator.push(context, WebDavPage.routeNoAnim());
        break;
      case 'emby':
        if (!mounted) return;
        await _openEmbyPageWithUi(context);
        break;
    }
  }

  Widget _buildFolderHeaderGlass({
    required bool hasQuery,
    required bool hasScrollableContent,
  }) {
    final isSubfolder = _stack.length > 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
      child: Glass(
        radius: 20,
        blur: 18,
        padding: const EdgeInsets.fromLTRB(2, 0, 4, 8),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: _onBack,
                  icon: const Icon(Icons.arrow_back),
                  tooltip: '返回',
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isSubfolder) ...[
                        Text(
                          _title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          _parentBreadcrumb(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppThemeColors.subtext,
                          ),
                        ),
                      ] else
                        _BrowseToolbarTitle(
                          _title,
                          collapseExtent: _folderFilterBarHeight,
                          controller:
                              hasScrollableContent ? _scrollController : null,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: _searchExpanded || hasQuery ? '收起搜索' : '展开搜索',
                  onPressed: () => _toggleSearchUi(hasQuery),
                  icon: Icon(
                    _searchExpanded || hasQuery ? Icons.close : Icons.search,
                  ),
                ),
                TopActionMenu<String>(
                  tooltip: '更多',
                  items: [
                    const TopActionMenuItem(
                        value: 'search_scope',
                        icon: Icons.search_outlined,
                        label: '搜索范围'),
                    const TopActionMenuItem(
                        value: 'history', icon: Icons.history, label: '历史记录'),
                    const TopActionMenuItem(
                        value: 'settings',
                        icon: Icons.settings_outlined,
                        label: '设置'),
                    const TopActionMenuItem(
                        value: 'refresh', icon: Icons.refresh, label: '刷新'),
                    if (_stack.isNotEmpty && _stack.last.kind == CtxKind.local)
                      const TopActionMenuItem(
                          value: 'add', icon: Icons.add, label: '添加文件'),
                    if (_tagEnabled)
                      const TopActionMenuItem(
                          value: 'tag_manager',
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
                  ],
                  onSelected: _handleFolderMoreAction,
                ),
              ],
            ),
            if (_searchExpanded || hasQuery) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: TextField(
                  onChanged: _onSearchQueryChanged,
                  decoration: InputDecoration(
                    hintText: _searchHintText(),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _q.trim().isEmpty
                        ? IconButton(
                            tooltip: '收起',
                            icon: const Icon(Icons.expand_less),
                            onPressed: () {
                              _searchExpanded = false;
                              _refreshFolderDetailState();
                            },
                          )
                        : IconButton(
                            tooltip: '清空',
                            icon: const Icon(Icons.close),
                            onPressed: () => _onSearchQueryChanged(''),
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
    );
  }

  Widget _buildFolderFilterBar() {
    final tagId = _selectedTagId;
    final hasTag = tagId != null && tagId.isNotEmpty;
    final tagName = hasTag ? TagStore.I.tagById(tagId)?.name : null;
    Widget chip(IconData icon, String label, VoidCallback onTap) => ControlChip(
          icon: icon,
          label: label,
          selected: true,
          compact: true,
          onTap: onTap,
        );

    return SizedBox(
      height: _folderFilterBarHeight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 1, 12, 1),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_tagEnabled) ...[
                      chip(
                        hasTag ? Icons.sell : Icons.sell_outlined,
                        tagName ?? (hasTag ? '已筛选' : '标签'),
                        _showTagFilterPanel,
                      ),
                      const SizedBox(width: 6),
                    ],
                    chip(
                      pageViewModeIcon(_active.viewMode),
                      pageViewModeLabel(_active.viewMode),
                      _pickView,
                    ),
                    const SizedBox(width: 6),
                    chip(
                      pageSortKeyIcon(_active.sortKey),
                      pageSortKeyLabel(_active.sortKey),
                      _pickSort,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            ControlChip(
              icon: _active.asc ? Icons.arrow_upward : Icons.arrow_downward,
              label: _active.asc ? '升序，点击切换为降序' : '降序，点击切换为升序',
              selected: true,
              compact: true,
              iconOnly: true,
              onTap: () => _updateActiveLayerSettings((s) => s.asc = !s.asc),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFolderFilterSummary({
    required bool hasScopeInfo,
    required bool scopedLoading,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Glass(
        radius: 12,
        blur: 0,
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                [
                  '搜索: ${_q.trim()}',
                  if (hasScopeInfo)
                    '范围: ${_searchScope == FolderSearchScope.singleCollection ? _searchScopeChipLabel().replaceFirst('范围: ', '') : _searchScopeBaseLabel(_searchScope)}',
                  if (scopedLoading) '搜索中…',
                ].join('  ·  '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () {
                _q = '';
                _searchExpanded = false;
                _clearScopeSearchState();
                _selectedTagId = null;
                _refreshFolderDetailState();
              },
              child: const Text('清空'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFolderSelectionBar(List<Entry> list, int selectedCount) {
    return SelectionBar(
      title: selectedCount > 0 ? '已选择 $selectedCount 项' : '选择模式',
      actions: [
        SelectionBarAction(
          icon: Icons.sell_outlined,
          label: '标记',
          onTap: () => _tagSelectedEntries(list),
        ),
        SelectionBarAction(
          icon: Icons.close,
          label: '取消',
          onTap: () {
            _clearSelection();
            _refreshFolderDetailState();
          },
        ),
      ],
    );
  }
}
