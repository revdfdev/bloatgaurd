// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/theme_catalog.dart';
import '../controllers/theme_studio_controller.dart';
import 'theme_editor_dialog.dart';

class ThemeStudioView extends GetView<ThemeStudioController> {
  const ThemeStudioView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = (width / 185).floor().clamp(2, 5);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme Studio'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search themes…',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
            ),
          ),
          Obx(() {
            final activeGroup = controller.selectedGroup.value;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: controller.groups.map((grp) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(grp),
                      selected: activeGroup == grp,
                      onSelected: (_) => controller.setGroup(grp),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
          const SizedBox(height: 6),
          Expanded(
            child: Obx(() {
              final activeId = controller.activeThemeId;
              final items = controller.filteredThemes;
              final showActionCards =
                  controller.searchQuery.value.isEmpty &&
                      (controller.selectedGroup.value ==
                              ThemeStudioController.groupAll ||
                          controller.selectedGroup.value ==
                              ThemeStudioController.groupMyThemes);
              final extraCount = showActionCards ? 2 : 0;

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.32,
                ),
                itemCount: items.length + extraCount,
                itemBuilder: (ctx, index) {
                  if (showActionCards && index == 0) {
                    return _ActionCard(
                      icon: Icons.add_circle_outline,
                      title: 'Create Theme',
                      subtitle: 'Custom palette',
                      onTap: () async {
                        final created = await showThemeEditorDialog(context);
                        if (created != null) {
                          controller.saveCustomTheme(created);
                        }
                      },
                    );
                  }
                  if (showActionCards && index == 1) {
                    final isSys = activeId == ThemeCatalog.systemThemeId;
                    return _SystemThemeCard(
                      selected: isSys,
                      onTap: () =>
                          controller.selectTheme(ThemeCatalog.systemThemeId),
                    );
                  }
                  final info = items[index - extraCount];
                  final isCustom =
                      info.id.startsWith(ThemeCatalog.customPrefix);
                  return _ThemeCard(
                    info: info,
                    selected: info.id == activeId,
                    isCustom: isCustom,
                    onTap: () => controller.selectTheme(info.id),
                    onEdit: isCustom
                        ? () async {
                            final edited = await showThemeEditorDialog(
                              context,
                              existing: info,
                            );
                            if (edited != null) {
                              controller.saveCustomTheme(edited);
                            }
                          }
                        : null,
                    onDelete: isCustom
                        ? () => controller.deleteCustomTheme(info.id)
                        : null,
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.45),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 28, color: theme.colorScheme.primary),
              const SizedBox(height: 6),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                subtitle,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SystemThemeCard extends StatelessWidget {
  const _SystemThemeCard({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.brightness_auto_outlined,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const Spacer(),
                  if (selected)
                    Icon(
                      Icons.check_circle,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                ],
              ),
              const Spacer(),
              Text(
                'Follow System',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Matches system',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.info,
    required this.selected,
    required this.isCustom,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final AppThemeInfo info;
  final bool selected;
  final bool isCustom;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: info.canvas,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? info.primary
                  : info.content.withValues(alpha: 0.22),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: info.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    _Dot(color: info.primary),
                    _Dot(color: info.secondary),
                    _Dot(color: info.accent),
                    const Spacer(),
                    if (selected)
                      Icon(Icons.check_circle, size: 16, color: info.primary),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          info.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: info.content,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          info.group,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: info.content.withValues(alpha: 0.65),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isCustom) ...[
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      iconSize: 16,
                      color: info.content,
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      iconSize: 16,
                      color: info.content,
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24),
      ),
    );
  }
}
