import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../ui/kit.dart';
import 'tag_models.dart';

class TagInteractionHelpers {
  TagInteractionHelpers._();

  static Future<Set<String>?> showEditTargetTagsDialog(
    BuildContext context, {
    required TagTargetMeta meta,
    required List<Tag> allTags,
    required Set<String> initialSelected,
  }) {
    return showDialog<Set<String>>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        final selected = Set<String>.from(initialSelected);
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final primary = Theme.of(ctx).colorScheme.primary;
            return AlertDialog(
              titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 6),
              contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
              actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              title: const Text(
                '编辑标签',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
              content: SizedBox(
                width: 520,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meta.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13, color: AppThemeColors.subtext),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final tag in allTags)
                            _TagChoiceChip(
                              label: tag.name,
                              dotColor: Color(tag.colorValue),
                              selected: selected.contains(tag.id),
                              onTap: () => setDialogState(() {
                                if (!selected.add(tag.id)) {
                                  selected.remove(tag.id);
                                }
                              }),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => setDialogState(() => selected.clear()),
                  child: Text('清空', style: TextStyle(color: primary)),
                ),
                const SizedBox(width: 4),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(null),
                  child: const Text('取消'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(selected),
                  child: const Text('确定'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static Future<Tag?> showStoreToTagMenu(
    BuildContext context, {
    required Offset globalPosition,
    required List<Tag> tagsForItem,
  }) async {
    final tagsWithDirectory =
        tagsForItem.where((tag) => tag.localPath != null).toList();
    if (tagsWithDirectory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('标签未绑定目录')),
      );
      return null;
    }

    return showMenu<Tag>(
      context: context,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      position: RelativeRect.fromLTRB(
        globalPosition.dx,
        globalPosition.dy,
        globalPosition.dx,
        globalPosition.dy,
      ),
      items: tagsWithDirectory.map((tag) {
        return PopupMenuItem<Tag>(
          value: tag,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sell_outlined,
                  size: 18, color: Color(tag.colorValue)),
              const SizedBox(width: 10),
              Flexible(child: Text('存入：${tag.name}')),
            ],
          ),
        );
      }).toList(),
    );
  }

  static Future<Set<String>?> showTagFilterBottomSheet(
    BuildContext context, {
    required List<Tag> tags,
    required Set<String> initialSelected,
  }) {
    return showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        final temp = Set<String>.from(initialSelected);
        var query = '';
        return StatefulBuilder(
          builder: (ctx2, setSheetState) {
            final filtered = query.trim().isEmpty
                ? tags
                : tags
                    .where((tag) => tag.name
                        .toLowerCase()
                        .contains(query.trim().toLowerCase()))
                    .toList();
            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(ctx2).size.height * 0.72,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Tag 筛选',
                              style: TextStyle(
                                  fontSize: 19, fontWeight: FontWeight.w700),
                            ),
                          ),
                          TextButton(
                            onPressed: () => setSheetState(() => temp.clear()),
                            child: Text('全部',
                                style: TextStyle(
                                    color:
                                        Theme.of(ctx2).colorScheme.primary)),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: TextField(
                        onChanged: (value) =>
                            setSheetState(() => query = value),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: '搜索标签',
                          prefixIcon: const Icon(Icons.search, size: 18),
                          suffixIcon: query.trim().isEmpty
                              ? null
                              : IconButton(
                                  tooltip: '清除',
                                  onPressed: () =>
                                      setSheetState(() => query = ''),
                                  icon: const Icon(Icons.close, size: 18),
                                ),
                          fillColor: AppThemeColors.chipBackground,
                        ),
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(child: Text('没有匹配的标签'))
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                              itemCount: filtered.length,
                              itemBuilder: (_, index) {
                                final tag = filtered[index];
                                final checked = temp.contains(tag.id);
                                final first = index == 0;
                                final last = index == filtered.length - 1;
                                return Material(
                                  color: AppThemeColors.glass,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(first ? 18 : 0),
                                    bottom: Radius.circular(last ? 18 : 0),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () => setSheetState(() {
                                      if (checked) {
                                        temp.remove(tag.id);
                                      } else {
                                        temp.add(tag.id);
                                      }
                                    }),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 13),
                                      decoration: BoxDecoration(
                                        border: last
                                            ? null
                                            : Border(
                                                bottom: BorderSide(
                                                  color: AppThemeColors.divider,
                                                  width: 0.5,
                                                ),
                                              ),
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 8,
                                            backgroundColor:
                                                Color(tag.colorValue),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(tag.name,
                                                style: const TextStyle(
                                                    fontSize: 16)),
                                          ),
                                          if (checked)
                                            Icon(Icons.check_rounded,
                                                color: Theme.of(ctx2)
                                                    .colorScheme
                                                    .primary),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              temp.isEmpty
                                  ? '当前：全部文件'
                                  : '当前：已选 ${temp.length} 个 Tag',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13, color: AppThemeColors.subtext),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx2),
                            child: const Text('取消'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx2, temp),
                            child: const Text('应用'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static String storedPathLabel(Tag tag) {
    return p.basename(tag.localPath ?? '');
  }
}
/// Pill-shaped tag option used in the edit-tags dialog.
///
/// A selected chip is tinted with the app accent and shows a check mark; an
/// unselected one is a plain grey pill with the tag's colour dot.
class _TagChoiceChip extends StatelessWidget {
  final String label;
  final Color dotColor;
  final bool selected;
  final VoidCallback onTap;

  const _TagChoiceChip({
    required this.label,
    required this.dotColor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? primary.withValues(alpha: AppThemeColors.dark ? 0.28 : 0.12)
              : AppThemeColors.chipBackground,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected)
              Icon(Icons.check_rounded, size: 16, color: primary)
            else
              CircleAvatar(radius: 5, backgroundColor: dotColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? primary : AppThemeColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
