// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../services/prefs_service.dart';
import 'app_theme.dart';
import 'theme_catalog.dart';

/// Manages built-in, system-following, and user-created custom themes with persistence.
class ThemeService extends GetxService {
  static ThemeService get to => Get.find<ThemeService>();

  final RxString _selectedId = ThemeCatalog.defaultThemeId.obs;
  final RxList<AppThemeInfo> customThemes = <AppThemeInfo>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<PrefsService>()) {
      final prefs = PrefsService.to;
      customThemes.assignAll(prefs.loadCustomThemes());
      _selectedId.value = prefs.selectedThemeId;
    }
  }

  String get selectedId => _selectedId.value;
  bool get isFollowingSystem => _selectedId.value == ThemeCatalog.systemThemeId;

  AppThemeInfo get currentInfo {
    if (isFollowingSystem) {
      final brightness =
          WidgetsBinding.instance.platformDispatcher.platformBrightness;
      final id = brightness == Brightness.dark
          ? ThemeCatalog.darkDefaultId
          : ThemeCatalog.lightDefaultId;
      return ThemeCatalog.byId(id);
    }
    return ThemeCatalog.byId(_selectedId.value, custom: customThemes);
  }

  ThemeData get activeThemeData => AppTheme.buildThemeInfo(currentInfo);

  void changeTheme(String themeId) {
    _selectedId.value = themeId;
    if (Get.isRegistered<PrefsService>()) {
      PrefsService.to.setSelectedThemeId(themeId);
    }
    final info = currentInfo;
    Get.changeTheme(AppTheme.buildThemeInfo(info));
    Get.changeThemeMode(
      isFollowingSystem
          ? ThemeMode.system
          : (info.isDark ? ThemeMode.dark : ThemeMode.light),
    );
  }

  void saveCustomTheme(AppThemeInfo theme, {bool apply = true}) {
    final idx = customThemes.indexWhere((t) => t.id == theme.id);
    if (idx >= 0) {
      customThemes[idx] = theme;
    } else {
      customThemes.add(theme);
    }
    if (Get.isRegistered<PrefsService>()) {
      PrefsService.to.saveCustomThemes(customThemes);
    }
    if (apply) {
      changeTheme(theme.id);
    }
  }

  void deleteCustomTheme(String id) {
    customThemes.removeWhere((t) => t.id == id);
    if (Get.isRegistered<PrefsService>()) {
      PrefsService.to.saveCustomThemes(customThemes);
    }
    if (_selectedId.value == id) {
      changeTheme(ThemeCatalog.defaultThemeId);
    }
  }
}
