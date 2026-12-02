part of '../pages.dart';

typedef _FolderGalleryRow = ({
  int start,
  int end,
  bool compactDirectory,
  bool fullBleed,
});

const _landscapeGalleryImageWidth = 1920;

bool _isImageEntry(Entry e) {
  if (e.isDir) return false;
  if (e.typeKey == 'emby_image') return true;
  if (e.isEmby) return false;
  if (e.isWebDav) return _isImgName(e.name);
  if (e.localPath != null) return isPageImagePath(e.localPath!);
  return _isImgName(e.name);
}

List<_FolderGalleryRow> _folderGalleryRows(
  List<Entry> entries,
  int columns, {
  required bool landscape,
}) {
  final rows = <_FolderGalleryRow>[];
  final directoriesOnly = entries.every((entry) => entry.isDir);
  var start = 0;
  while (start < entries.length) {
    final compactDirectory = entries[start].isDir && !directoriesOnly;
    final fullBleed =
        landscape && (directoriesOnly || _isImageEntry(entries[start]));
    var end = start + 1;
    if (!compactDirectory && !fullBleed) {
      while (end < entries.length &&
          end - start < columns &&
          (directoriesOnly || !entries[end].isDir) &&
          !(landscape && _isImageEntry(entries[end]))) {
        end++;
      }
    }
    rows.add((
      start: start,
      end: end,
      compactDirectory: compactDirectory,
      fullBleed: fullBleed,
    ));
    start = end;
  }
  return rows;
}

double _folderGalleryRowSpacing(bool compactDirectory) =>
    compactDirectory ? 6 : 12;

double _folderGalleryRowHeight(_FolderGalleryRow row, double width,
    SliverGridDelegateWithFixedCrossAxisCount layout, double viewportHeight) {
  if (row.fullBleed) return viewportHeight;
  if (row.compactDirectory) return 64;
  final columns = layout.crossAxisCount;
  final spacing = layout.crossAxisSpacing;
  return _gridRowStride(width, columns, spacing, layout.childAspectRatio) -
      spacing;
}

class _FolderEntryInteractive extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final GestureTapDownCallback? onSecondaryTapDown;
  final BorderRadius borderRadius;

  const _FolderEntryInteractive({
    required this.child,
    required this.onTap,
    required this.onLongPress,
    required this.onSecondaryTapDown,
    required this.borderRadius,
  });

  @override
  State<_FolderEntryInteractive> createState() =>
      _FolderEntryInteractiveState();
}

class _FolderEntryInteractiveState extends State<_FolderEntryInteractive> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scale = _pressed ? 0.988 : 1.0;
    return AnimatedScale(
      scale: scale,
      duration: const Duration(milliseconds: 105),
      curve: Curves.easeOutCubic,
      child: InkWell(
        borderRadius: widget.borderRadius,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        onSecondaryTapDown: widget.onSecondaryTapDown,
        onHighlightChanged: _setPressed,
        splashColor: AppThemeColors.splash,
        highlightColor: AppThemeColors.highlight,
        child: widget.child,
      ),
    );
  }
}

extension _FolderDetailRendering on _FolderDetailPageState {
  Widget _fadeInPreview(Widget child, {Object? keySeed}) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 170),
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

  Widget _animatedImageFile(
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

  Widget _animatedNetworkImage(
    String url, {
    required Widget errorFallback,
    Map<String, String>? headers,
    BoxFit fit = BoxFit.cover,
    int cacheWidth = 720,
  }) {
    return CachedNetworkImage(
      imageUrl: url,
      httpHeaders: headers,
      fit: fit,
      memCacheWidth: cacheWidth,
      fadeInDuration: const Duration(milliseconds: 160),
      fadeOutDuration: const Duration(milliseconds: 80),
      placeholder: (_, __) => errorFallback,
      errorWidget: (_, __, ___) => errorFallback,
    );
  }

  Widget _buildImmersiveLoadingBody({bool compact = false}) {
    switch (_active.viewMode) {
      case ViewMode.list:
        return ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: compact ? 4 : 7,
          itemBuilder: (_, __) => const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: _FolderListSkeletonItem(),
          ),
        );
      case ViewMode.gallery:
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          itemCount: compact ? 4 : 6,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 420,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
          ),
          itemBuilder: (_, __) => const _FolderGridSkeletonItem(wide: true),
        );
      case ViewMode.grid:
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          itemCount: compact ? 6 : 10,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.95,
          ),
          itemBuilder: (_, __) => const _FolderGridSkeletonItem(),
        );
    }
  }

  SliverGridDelegateWithFixedCrossAxisCount _folderGridLayout(double width) {
    final isGrid = _active.viewMode == ViewMode.grid;
    final spacing = isGrid ? 10.0 : 12.0;
    final automatic = _automaticGridColumns(width, isGrid ? 220 : 420, spacing);
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: isGrid ? _active.gridColumns ?? automatic : automatic,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      childAspectRatio: isGrid ? 0.95 : 1.45,
    );
  }

  Widget _buildByMode(
      List<Entry> entries, List<String> imgs, List<String> vids) {
    _syncEntryAnchorKeys(entries);
    final firstIndexByKey = <String, int>{};
    for (var i = 0; i < entries.length; i++) {
      final key = _imageSourceKeyForEntry(entries[i]).trim();
      if (key.isNotEmpty) firstIndexByKey.putIfAbsent(key, () => i);
    }

    Widget itemWithAnchor(int index, Widget child) {
      final entry = entries[index];
      final key = _imageSourceKeyForEntry(entry).trim();
      return firstIndexByKey[key] == index
          ? _wrapWithEntryAnchor(entry, child)
          : child;
    }

    return LayoutBuilder(builder: (context, constraints) {
      final mode = _active.viewMode;
      final width = max(0.0, constraints.maxWidth - 24);
      final layout = _folderGridLayout(width);
      final galleryRows = mode == ViewMode.gallery
          ? _folderGalleryRows(entries, layout.crossAxisCount,
              landscape:
                  MediaQuery.orientationOf(context) == Orientation.landscape)
          : null;
      final content = CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFloatingHeader(
            child: ColoredBox(
              color: AppThemeColors.bg,
              child: _buildFolderFilterBar(),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: galleryRows == null ? 12 : 0,
              vertical: mode == ViewMode.list ? 8 : 12,
            ),
            sliver: mode == ViewMode.list
                ? SliverFixedExtentList.builder(
                    itemExtent: 88,
                    itemCount: entries.length,
                    itemBuilder: (_, i) {
                      final entry = entries[i];
                      return itemWithAnchor(
                        i,
                        _BrowseGroupedRow(
                          first: i == 0 || entries[i - 1].isDir != entry.isDir,
                          last: i == entries.length - 1 ||
                              entries[i + 1].isDir != entry.isDir,
                          builder: (radius) =>
                              _listItem(entry, entries, imgs, vids, radius),
                        ),
                      );
                    },
                  )
                : galleryRows != null
                    ? SliverVariedExtentList.builder(
                        itemCount: galleryRows.length,
                        itemExtentBuilder: (i, _) {
                          if (i >= galleryRows.length) return null;
                          final row = galleryRows[i];
                          return _folderGalleryRowHeight(
                                  row, width, layout, constraints.maxHeight) +
                              _folderGalleryRowSpacing(row.compactDirectory);
                        },
                        itemBuilder: (_, i) {
                          final row = galleryRows[i];
                          if (row.fullBleed) {
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: _folderGalleryRowSpacing(false),
                              ),
                              child: itemWithAnchor(
                                row.start,
                                _cardItem(
                                    entries[row.start], entries, imgs, vids,
                                    fullBleed: true),
                              ),
                            );
                          }
                          return Padding(
                            padding: EdgeInsets.fromLTRB(
                              12,
                              0,
                              12,
                              _folderGalleryRowSpacing(row.compactDirectory),
                            ),
                            child: row.compactDirectory
                                ? itemWithAnchor(
                                    row.start,
                                    _galleryDirectoryRow(entries[row.start],
                                        entries, imgs, vids),
                                  )
                                : Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (var col = 0;
                                          col < layout.crossAxisCount;
                                          col++) ...[
                                        if (col > 0)
                                          SizedBox(
                                              width: layout.crossAxisSpacing),
                                        Expanded(
                                          child: row.start + col < row.end
                                              ? itemWithAnchor(
                                                  row.start + col,
                                                  _cardItem(
                                                      entries[row.start + col],
                                                      entries,
                                                      imgs,
                                                      vids,
                                                      fillCover: entries[
                                                              row.start + col]
                                                          .isDir),
                                                )
                                              : const SizedBox.shrink(),
                                        ),
                                      ],
                                    ],
                                  ),
                          );
                        },
                      )
                    : SliverGrid.builder(
                        gridDelegate: layout,
                        itemCount: entries.length,
                        itemBuilder: (_, i) => itemWithAnchor(
                          i,
                          _cardItem(entries[i], entries, imgs, vids),
                        ),
                      ),
          ),
        ],
      );
      if (mode != ViewMode.grid || !_gridPinchEnabled) return content;
      return _GridPinch(
        onStep: (step) {
          final current = _active.gridColumns ?? layout.crossAxisCount;
          final next = (current + step).clamp(_minGridColumns, _maxGridColumns);
          if (next != current) {
            _updateActiveLayerSettings(
                (settings) => settings.gridColumns = next);
            _keepGridRowVisible(
              _scrollController,
              headerExtent: _folderFilterBarHeight + 12,
              oldColumns: layout.crossAxisCount,
              newColumns: next,
              oldStride: _gridRowStride(width, layout.crossAxisCount,
                  layout.crossAxisSpacing, layout.childAspectRatio),
              newStride: _gridRowStride(width, next, layout.crossAxisSpacing,
                  layout.childAspectRatio),
            );
          }
        },
        child: content,
      );
    });
  }

  Widget _galleryDirectoryRow(Entry e, List<Entry> visibleEntries,
      List<String> imgs, List<String> vids) {
    final selected = _isEntrySelected(e);
    final choosing = _selectionMode && _isEntrySelectable(e);
    final primary = Theme.of(context).colorScheme.primary;
    final origin = _usingScopeSearch ? (e.origin ?? '').trim() : '';
    const radius = BorderRadius.all(Radius.circular(8));

    return Material(
      color: selected
          ? Color.alphaBlend(
              primary.withValues(alpha: 0.12), AppThemeColors.glass)
          : AppThemeColors.glass,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: _FolderEntryInteractive(
        borderRadius: radius,
        onSecondaryTapDown: (d) => _ctxEntryMenu(e, d.globalPosition),
        onLongPress: () => _onEntryLongPress(e),
        onTap: () => _onEntryTap(e,
            visibleEntries: visibleEntries, imgs: imgs, vids: vids),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 46,
                child: ClipRRect(
                  borderRadius: radius,
                  child: _entryDirThumb(e),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(e.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    if (origin.isNotEmpty)
                      Flexible(
                        child: Text(origin,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: AppThemeColors.subtext, fontSize: 11)),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected
                    ? Icons.check_circle
                    : choosing
                        ? Icons.radio_button_unchecked
                        : Icons.chevron_right,
                color: selected ? primary : AppThemeColors.subtext,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _folderImagePreview(Widget image,
      {required String keySeed, required bool fullBleed}) {
    return _fadeInPreview(
      fullBleed
          ? SizedBox.expand(child: image)
          : _ProportionalPreviewBox(child: image),
      keySeed: keySeed,
    );
  }

  Widget _embyCoverPreview(
    String url, {
    required bool fill,
    required Widget errorFallback,
  }) {
    if (url.trim().isEmpty) return errorFallback;
    final uri = Uri.tryParse(url);
    final previewUrl = fill && uri != null
        ? uri.replace(queryParameters: {
            ...uri.queryParameters,
            'maxWidth': '$_landscapeGalleryImageWidth',
          }).toString()
        : url;
    return _folderImagePreview(
      _animatedNetworkImage(
        previewUrl,
        cacheWidth: fill ? _landscapeGalleryImageWidth : 720,
        errorFallback: errorFallback,
      ),
      keySeed: previewUrl,
      fullBleed: fill,
    );
  }

  Widget _embyThumb(Entry e, {bool fullBleed = false}) => _embyCoverPreview(
        e.embyCoverUrl ?? '',
        fill: fullBleed,
        errorFallback: const _CoverPlaceholder(),
      );

  Widget _webDavThumb(Entry e, {bool fullBleed = false}) {
    if (e.isDir) return const _FolderPreviewBox();

    final accId = e.wdAccountId;
    if (accId == null) return const _CoverPlaceholder();

    final acc = _wdAccMap[accId];
    if (acc == null) return const _CoverPlaceholder();

    final client = _wdClientMap[accId] ?? WebDavClient(acc);
    final href = (e.wdHref != null && e.wdHref!.trim().isNotEmpty)
        ? e.wdHref!.trim()
        : (e.wdRelPath != null
            ? client.resolveRel(e.wdRelPath!).toString()
            : '');

    if (_isImgName(e.name)) {
      final uri = client.resolveHref(href);
      return _folderImagePreview(
        _animatedNetworkImage(
          uri.toString(),
          headers: acc.authHeaders,
          cacheWidth: fullBleed ? _landscapeGalleryImageWidth : 720,
          errorFallback: const _CoverPlaceholder(),
        ),
        keySeed: uri.toString(),
        fullBleed: fullBleed,
      );
    }

    if (_isVidName(e.name)) {
      final key = '${e.wdAccountId}|$href';
      final fut = _wdVideoThumbJobs.putIfAbsent(key, () async {
        final cached =
            await client.cacheFileForHref(href, suggestedName: e.name);
        if (await cached.exists() && await cached.length() > 0) {
          return ThumbCache.getOrCreateVideoPreviewFrame(
              cached.path, Duration.zero);
        }
        if (!_wdAutoVideoThumb) return null;
        return getPageWebDavVideoThumbFile(client, href, e.name,
            maxBytes: _wdVideoThumbMaxBytes, expectedSize: e.size);
      });

      return FutureBuilder<File?>(
        future: fut,
        builder: (_, snap) {
          if (snap.data != null) {
            return _folderImagePreview(
              _animatedImageFile(
                snap.data!,
                errorFallback: const _VideoPlaceholder(),
              ),
              keySeed: snap.data!.path,
              fullBleed: fullBleed,
            );
          }
          return const _VideoPlaceholder();
        },
      );
    }

    return const _CoverPlaceholder();
  }

  Widget _entryDirThumb(Entry e, {bool fill = false}) {
    if (!e.isDir) return const _CoverPlaceholder();
    final placeholder = _FolderCoverPlaceholder(large: fill);

    Widget coverOrPlaceholder() => e.isEmby
        ? _embyCoverPreview(e.embyCoverUrl ?? '',
            fill: fill, errorFallback: placeholder)
        : placeholder;

    return FutureBuilder<_CoverInfo?>(
      future: _getFolderCoverInfo(e),
      builder: (context, snap) {
        final info = snap.data;
        if (info == null) return coverOrPlaceholder();

        if (info.source == 'emby') {
          final url = (info.embyCoverUrl ?? '').trim();
          if (url.isEmpty) return coverOrPlaceholder();
          return _embyCoverPreview(url,
              fill: fill,
              errorFallback:
                  url == e.embyCoverUrl ? placeholder : coverOrPlaceholder());
        }

        if (info.source == 'webdav') {
          final mockEntry = Entry(
            isDir: false,
            name: p.basename(info.wdRelPath ?? ''),
            size: 0,
            modified: DateTime.now(),
            typeKey: info.isVideo ? 'video' : 'image',
            origin: null,
            wdAccountId: info.wdAccountId,
            wdRelPath: info.wdRelPath,
            wdHref: info.wdHref,
          );
          return _webDavThumb(mockEntry, fullBleed: fill);
        }

        final path = info.localPath!;
        return _folderImagePreview(
          info.isVideo
              ? VideoThumbImage(videoPath: path)
              : _animatedImageFile(File(path), errorFallback: placeholder),
          keySeed: path,
          fullBleed: fill,
        );
      },
    );
  }

  String _entryKindLabel(Entry e) =>
      e.isDir ? '目录' : (_isImageEntry(e) ? '图片' : '视频');

  String _entrySubtitle(Entry e, {required bool includeSize}) {
    final kind = _entryKindLabel(e);
    final sizePart = (!includeSize || e.isDir || e.size <= 0)
        ? kind
        : '$kind · ${_fmtSize(e.size)}';
    final showOrigin = _usingScopeSearch ? (e.origin ?? '').trim() : '';
    if (showOrigin.isEmpty) return sizePart;
    return '$sizePart · $showOrigin';
  }

  Widget _listItem(Entry e, List<Entry> visibleEntries, List<String> imgs,
      List<String> vids, BorderRadius radius) {
    if (e.isLoading) {
      return const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    if (e.typeKey == 'hint') {
      return Center(
        child: ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(e.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(e.origin ?? '',
              maxLines: 3, overflow: TextOverflow.ellipsis),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('请回到收藏夹列表 → 右键/长按收藏夹 → 编辑（管理来源）')));
          },
        ),
      );
    }
    if (e.typeKey == 'emby_login') {
      return Center(
        child: ListTile(
          leading: const Icon(Icons.account_circle_outlined),
          title: Text(e.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(e.origin ?? 'Emby 需要登录或配置异常',
              maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: () => _openEmbyPageWithUi(context),
        ),
      );
    }
    if (e.typeKey == 'emby_empty') {
      return Center(
        child: ListTile(
          leading: const Icon(Icons.bookmark_border),
          title: Text(e.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(e.origin ?? 'Emby 收藏为空',
              maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: () => _openEmbyPageWithUi(context),
        ),
      );
    }
    if (e.typeKey == 'wd_error') {
      return Center(
        child: ListTile(
          leading: const Icon(Icons.cloud_off_outlined),
          title: Text(e.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(e.origin ?? 'WebDAV 加载失败',
              maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: () => Navigator.push(context, WebDavPage.routeNoAnim()),
        ),
      );
    }

    final selected = _isEntrySelected(e);
    final selectable = _isEntrySelectable(e);

    Widget leading;
    if (e.isDir) {
      leading = _entryDirThumb(e);
    } else if (e.isEmby) {
      leading = _embyThumb(e);
    } else if (e.isWebDav) {
      leading = _webDavThumb(e);
    } else if ((e.localPath ?? '').trim().isNotEmpty &&
        isPageImagePath(e.localPath!)) {
      leading = _fadeInPreview(
        _ProportionalPreviewBox(
          child: _animatedImageFile(
            File(e.localPath!),
            fit: BoxFit.cover,
            errorFallback: const _CoverPlaceholder(),
          ),
        ),
        keySeed: e.localPath,
      );
    } else if ((e.localPath ?? '').trim().isNotEmpty &&
        isPageVideoPath(e.localPath!)) {
      leading = _fadeInPreview(
        _ProportionalPreviewBox(
          child: VideoThumbImage(videoPath: e.localPath!),
        ),
        keySeed: e.localPath,
      );
    } else {
      leading = const _CoverPlaceholder();
    }

    return Ink(
      color: selected
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.10)
          : null,
      child: _FolderEntryInteractive(
        borderRadius: radius,
        onSecondaryTapDown: (d) => _ctxEntryMenu(e, d.globalPosition),
        onLongPress: () => _onEntryLongPress(e),
        onTap: () => _onEntryTap(e,
            visibleEntries: visibleEntries, imgs: imgs, vids: vids),
        child: Align(
          alignment: Alignment.center,
          child: ListTile(
            leading: SizedBox(
              width: 56,
              height: 56,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  children: [
                    Positioned.fill(child: leading),
                    if (selected)
                      const Positioned(
                        right: 4,
                        top: 4,
                        child: Icon(Icons.check_circle, color: Colors.white),
                      ),
                  ],
                ),
              ),
            ),
            title: Text(e.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              _entrySubtitle(e, includeSize: true),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: _selectionMode && selectable && !selected
                ? const Icon(Icons.radio_button_unchecked, size: 20)
                : null,
          ),
        ),
      ),
    );
  }

  Widget _cardItem(
      Entry e, List<Entry> visibleEntries, List<String> imgs, List<String> vids,
      {bool fullBleed = false, bool fillCover = false}) {
    final radius = fullBleed ? BorderRadius.zero : BorderRadius.circular(14);

    if (e.isLoading) {
      return Card(
        elevation: 1,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: radius),
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (e.typeKey == 'emby_login' || e.typeKey == 'emby_empty') {
      final isLogin = e.typeKey == 'emby_login';
      return Card(
        elevation: 1,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: radius),
        child: InkWell(
          onTap: () => _openEmbyPageWithUi(context),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(
                    isLogin
                        ? Icons.account_circle_outlined
                        : Icons.bookmark_border,
                    size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(e.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(e.origin ?? '',
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget preview;
    IconData badge;
    final selected = _isEntrySelected(e);
    final selectable = _isEntrySelectable(e);

    if (e.isDir) {
      preview = _entryDirThumb(e, fill: fullBleed || fillCover);
      badge = e.isWebDav ? Icons.cloud_outlined : Icons.folder_outlined;
    } else if (e.isEmby) {
      preview = _embyThumb(e, fullBleed: fullBleed);
      badge = Icons.video_library_outlined;
    } else if (e.isWebDav) {
      preview = _webDavThumb(e, fullBleed: fullBleed);
      badge = _isImgName(e.name)
          ? Icons.image_outlined
          : (_isVidName(e.name)
              ? Icons.play_circle_outline
              : Icons.insert_drive_file_outlined);
    } else if (e.localPath != null && isPageImagePath(e.localPath!)) {
      preview = _folderImagePreview(
        _animatedImageFile(
          File(e.localPath!),
          errorFallback: const _CoverPlaceholder(),
        ),
        keySeed: e.localPath!,
        fullBleed: fullBleed,
      );
      badge = Icons.image_outlined;
    } else if (e.localPath != null && isPageVideoPath(e.localPath!)) {
      preview = _fadeInPreview(
        _ProportionalPreviewBox(
          child: VideoThumbImage(videoPath: e.localPath!),
        ),
        keySeed: e.localPath,
      );
      badge = Icons.play_circle_outline;
    } else {
      preview = const _CoverPlaceholder();
      badge = Icons.insert_drive_file_outlined;
    }

    return Card(
      margin: fullBleed ? EdgeInsets.zero : null,
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: selected
            ? BorderSide(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.6),
                width: 1.4,
              )
            : BorderSide.none,
      ),
      child: _FolderEntryInteractive(
        onSecondaryTapDown: (d) => _ctxEntryMenu(e, d.globalPosition),
        onLongPress: () => _onEntryLongPress(e),
        onTap: () => _onEntryTap(e,
            visibleEntries: visibleEntries, imgs: imgs, vids: vids),
        borderRadius: radius,
        child: LayoutBuilder(builder: (context, constraints) {
          final caption = ConstrainedBox(
            constraints: BoxConstraints(maxHeight: constraints.maxHeight / 2),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Text(
                      e.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: fullBleed ? Colors.white : null,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      _entrySubtitle(e, includeSize: false),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color:
                            fullBleed ? Colors.white70 : AppThemeColors.subtext,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
          final artwork = Stack(
            children: [
              Positioned.fill(child: preview),
              if (selected)
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child:
                        const Icon(Icons.check, size: 14, color: Colors.white),
                  ),
                ),
              if (_selectionMode && selectable && !selected)
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.32),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.circle_outlined,
                        size: 14, color: Colors.white),
                  ),
                ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(999)),
                  child: Icon(badge, size: 16, color: Colors.white),
                ),
              ),
              if (fullBleed)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
                      child: caption,
                    ),
                  ),
                ),
            ],
          );
          if (fullBleed) return artwork;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [Expanded(child: artwork), caption],
          );
        }),
      ),
    );
  }

  String _fmtSize(int bytes) {
    if (bytes <= 0) return '0 B';
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    double v = bytes.toDouble();
    int i = 0;
    while (v >= 1024 && i < units.length - 1) {
      v /= 1024;
      i++;
    }
    return '${v.toStringAsFixed(i == 0 ? 0 : 1)} ${units[i]}';
  }
}

/// 文件夹封面占位（用于没有找到媒体文件时）
class _FolderCoverPlaceholder extends StatelessWidget {
  final bool large;

  const _FolderCoverPlaceholder({this.large = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary.withValues(alpha: 0.10),
            scheme.secondary.withValues(alpha: 0.08),
            scheme.tertiary.withValues(alpha: 0.06),
          ],
        ),
      ),
      child: Center(
        child: Icon(Icons.folder_outlined,
            color: scheme.onSurface.withValues(alpha: 0.55),
            size: large ? 48 : 26),
      ),
    );
  }
}
