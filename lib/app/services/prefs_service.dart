import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../core/theme/theme_catalog.dart';

/// Persists preferences using platform secure storage
/// (Android Keystore / EncryptedSharedPreferences, Linux libsecret, macOS Keychain, Windows DPAPI).
class PrefsService extends GetxService {
  PrefsService._(
    this._storage,
    this._onboardingCompleted,
    this._selectedThemeId,
    this._useUninstallForSystem,
    this._showUnlistedSystem,
    this._customThemes,
  );

  static PrefsService get to => Get.find<PrefsService>();

  static const _keyOnboardingDone = 'onboarding_completed';
  static const _keyThemeId = 'selected_theme_id';
  static const _keyCustomThemes = 'custom_themes_json';
  static const _keyUseUninstall = 'use_uninstall_for_system';
  static const _keyShowUnlistedSystem = 'show_unlisted_system';

  final FlutterSecureStorage _storage;
  bool _onboardingCompleted;
  String _selectedThemeId;
  bool _useUninstallForSystem;
  bool _showUnlistedSystem;
  List<AppThemeInfo> _customThemes;

  static Future<PrefsService> init({FlutterSecureStorage? storage}) async {
    final store = storage ?? const FlutterSecureStorage();

    String? readOnboarding;
    String? readTheme;
    String? readUninstall;
    String? readUnlisted;
    String? readCustom;
    try {
      readOnboarding = await store.read(key: _keyOnboardingDone);
      readTheme = await store.read(key: _keyThemeId);
      readUninstall = await store.read(key: _keyUseUninstall);
      readUnlisted = await store.read(key: _keyShowUnlistedSystem);
      readCustom = await store.read(key: _keyCustomThemes);
    } catch (_) {
      // Fallback to defaults if keyring/keystore is unavailable.
    }

    return PrefsService._(
      store,
      readOnboarding == 'true',
      readTheme ?? ThemeCatalog.defaultThemeId,
      readUninstall == 'true',
      readUnlisted == 'true',
      _decodeCustomThemes(readCustom),
    );
  }

  bool get onboardingCompleted => _onboardingCompleted;

  Future<void> setOnboardingCompleted(bool value) async {
    _onboardingCompleted = value;
    await _safeWrite(_keyOnboardingDone, value.toString());
  }

  String get selectedThemeId => _selectedThemeId;

  Future<void> setSelectedThemeId(String id) async {
    _selectedThemeId = id;
    await _safeWrite(_keyThemeId, id);
  }

  bool get useUninstallForSystem => _useUninstallForSystem;

  Future<void> setUseUninstallForSystem(bool value) async {
    _useUninstallForSystem = value;
    await _safeWrite(_keyUseUninstall, value.toString());
  }

  bool get showUnlistedSystem => _showUnlistedSystem;

  Future<void> setShowUnlistedSystem(bool value) async {
    _showUnlistedSystem = value;
    await _safeWrite(_keyShowUnlistedSystem, value.toString());
  }

  List<AppThemeInfo> loadCustomThemes() => List.unmodifiable(_customThemes);

  Future<void> saveCustomThemes(List<AppThemeInfo> themes) async {
    _customThemes = List.of(themes);
    final encoded = jsonEncode(themes.map((t) => t.toJson()).toList());
    await _safeWrite(_keyCustomThemes, encoded);
  }

  Future<void> _safeWrite(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      // Keep in-memory state if secure storage backend is locked.
    }
  }

  static List<AppThemeInfo> _decodeCustomThemes(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => AppThemeInfo.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
