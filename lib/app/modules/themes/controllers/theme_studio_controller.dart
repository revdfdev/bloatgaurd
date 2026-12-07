// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/theme_catalog.dart';
import '../../../core/theme/theme_service.dart';

class ThemeStudioController extends GetxController {
  static const String groupAll = 'All';
  static const String groupMyThemes = 'My Themes';

  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxString selectedGroup = groupAll.obs;

  ThemeService get _themeService => ThemeService.to;

  String get activeThemeId => _themeService.selectedId;
  List<AppThemeInfo> get customThemes => _themeService.customThemes;

  List<String> get groups {
    final builtInGroups = <String>[];
    for (final t in ThemeCatalog.all) {
      if (!builtInGroups.contains(t.group)) {
        builtInGroups.add(t.group);
      }
    }
    return [groupAll, groupMyThemes, ...builtInGroups];
  }

  List<AppThemeInfo> get filteredThemes {
    final q = searchQuery.value;
    final grp = selectedGroup.value;
    final combined = <AppThemeInfo>[
      ..._themeService.customThemes,
      ...ThemeCatalog.all,
    ];
    return combined.where((t) {
      if (grp == groupMyThemes) {
        if (!t.id.startsWith(ThemeCatalog.customPrefix)) return false;
      } else if (grp != groupAll && t.group != grp) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay = '${t.name} ${t.group}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList(growable: false);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void onSearchChanged(String val) => searchQuery.value = val.trim().toLowerCase();

  void setGroup(String group) => selectedGroup.value = group;

  void selectTheme(String id) => _themeService.changeTheme(id);

  void saveCustomTheme(AppThemeInfo info) =>
      _themeService.saveCustomTheme(info, apply: true);

  void deleteCustomTheme(String id) => _themeService.deleteCustomTheme(id);
}
