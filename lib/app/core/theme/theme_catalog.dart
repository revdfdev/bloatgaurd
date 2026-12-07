// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class AppThemeInfo {
  const AppThemeInfo({
    required this.id,
    required this.name,
    required this.group,
    required this.isDark,
    required this.surface,
    required this.canvas,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.content,
  });

  final String id;
  final String name;
  final String group;
  final bool isDark;
  final Color surface;
  final Color canvas;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color content;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'group': group,
        'isDark': isDark,
        'surface': surface.toARGB32(),
        'canvas': canvas.toARGB32(),
        'primary': primary.toARGB32(),
        'secondary': secondary.toARGB32(),
        'accent': accent.toARGB32(),
        'content': content.toARGB32(),
      };

  factory AppThemeInfo.fromJson(Map<String, dynamic> json) {
    return AppThemeInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      group: json['group'] as String? ?? 'My Themes',
      isDark: json['isDark'] as bool? ?? true,
      surface: Color(json['surface'] as int),
      canvas: Color(json['canvas'] as int),
      primary: Color(json['primary'] as int),
      secondary: Color(json['secondary'] as int),
      accent: Color(json['accent'] as int),
      content: Color(json['content'] as int),
    );
  }
}

class ThemeCatalog {
  static const String systemThemeId = 'system';
  static const String defaultThemeId = 'mk-cyan-night';
  static const String lightDefaultId = 'mk-cyan-daylight';
  static const String darkDefaultId = 'mk-cyan-night';
  static const String customPrefix = 'custom-';

  static const List<AppThemeInfo> all = [
    AppThemeInfo(id: 'mk-cyan-night', name: 'Cyan Night', group: 'mkodekar Originals', isDark: true, surface: Color(0xFF101822), canvas: Color(0xFF0A1018), primary: Color(0xFF22D3EE), secondary: Color(0xFF38BDF8), accent: Color(0xFFA5F3FC), content: Color(0xFFE0EEF8)),
    AppThemeInfo(id: 'mk-paranoid-black', name: 'Paranoid Black', group: 'mkodekar Originals', isDark: true, surface: Color(0xFF000000), canvas: Color(0xFF000000), primary: Color(0xFF00E5FF), secondary: Color(0xFF18FFFF), accent: Color(0xFF80F4FF), content: Color(0xFFE8FBFF)),
    AppThemeInfo(id: 'mk-holo-blue', name: 'Holo Blue', group: 'mkodekar Originals', isDark: true, surface: Color(0xFF1D2125), canvas: Color(0xFF121417), primary: Color(0xFF33B5E5), secondary: Color(0xFF00D2FF), accent: Color(0xFF8ADCF5), content: Color(0xFFE9EEF1)),
    AppThemeInfo(id: 'mk-cyan-circuit', name: 'Cyan Circuit', group: 'mkodekar Originals', isDark: true, surface: Color(0xFF0C1020), canvas: Color(0xFF070A15), primary: Color(0xFF00F0FF), secondary: Color(0xFFFF3DCB), accent: Color(0xFF7DF9FF), content: Color(0xFFDDF7FF)),
    AppThemeInfo(id: 'mk-cyan-daylight', name: 'Cyan Daylight', group: 'mkodekar Originals', isDark: false, surface: Color(0xFFFFFFFF), canvas: Color(0xFFF0F8FD), primary: Color(0xFF008DC4), secondary: Color(0xFF00B8E6), accent: Color(0xFF2563EB), content: Color(0xFF0B2336)),
    AppThemeInfo(id: 'mk-ice', name: 'Ice', group: 'mkodekar Originals', isDark: false, surface: Color(0xFFF8FDFF), canvas: Color(0xFFE3F6FC), primary: Color(0xFF0086B8), secondary: Color(0xFF22CCEE), accent: Color(0xFF6D4AFF), content: Color(0xFF0A2A38)),
    AppThemeInfo(id: 'modern-light', name: 'Modern Light', group: 'Light Themes', isDark: false, surface: Color(0xFFFFFFFF), canvas: Color(0xFFF7FAF9), primary: Color(0xFFF03A47), secondary: Color(0xFF1F01B9), accent: Color(0xFF00AFB5), content: Color(0xFF363636)),
    AppThemeInfo(id: 'solarized-light', name: 'Solarized Light', group: 'Light Themes', isDark: false, surface: Color(0xFFFDF6E3), canvas: Color(0xFFEEE8D5), primary: Color(0xFF268BD2), secondary: Color(0xFF2AA198), accent: Color(0xFFD33682), content: Color(0xFF657B83)),
    AppThemeInfo(id: 'paper', name: 'Paper', group: 'Light Themes', isDark: false, surface: Color(0xFFFDFBF7), canvas: Color(0xFFF6F1E9), primary: Color(0xFFB45309), secondary: Color(0xFF6B7F5B), accent: Color(0xFF6B7F5B), content: Color(0xFF2B2620)),
    AppThemeInfo(id: 'modern-dark', name: 'Modern Dark', group: 'Dark Themes', isDark: true, surface: Color(0xFF18181B), canvas: Color(0xFF27272A), primary: Color(0xFFF03A47), secondary: Color(0xFF543CF7), accent: Color(0xFF00AFB5), content: Color(0xFFF8FAFC)),
    AppThemeInfo(id: 'solarized-dark', name: 'Solarized Dark', group: 'Dark Themes', isDark: true, surface: Color(0xFF002B36), canvas: Color(0xFF073642), primary: Color(0xFF268BD2), secondary: Color(0xFF2AA198), accent: Color(0xFFD33682), content: Color(0xFF839496)),
    AppThemeInfo(id: 'midnight-rose', name: 'Midnight Rose', group: 'Dark Themes', isDark: true, surface: Color(0xFF1A1523), canvas: Color(0xFF231D2F), primary: Color(0xFFFF7EB6), secondary: Color(0xFFBE95FF), accent: Color(0xFF33B1FF), content: Color(0xFFE0D4EB)),
    AppThemeInfo(id: 'charcoal', name: 'Charcoal', group: 'Dark Themes', isDark: true, surface: Color(0xFF121110), canvas: Color(0xFF1A1817), primary: Color(0xFFC65A1E), secondary: Color(0xFF8A7352), accent: Color(0xFF5F6B74), content: Color(0xFFE6DFD4)),
    AppThemeInfo(id: 'terminal', name: 'Terminal', group: 'Dark Themes', isDark: true, surface: Color(0xFF0A0E0A), canvas: Color(0xFF0D130D), primary: Color(0xFF39FF14), secondary: Color(0xFF00FFFF), accent: Color(0xFFFF8800), content: Color(0xFF39FF14)),
    AppThemeInfo(id: 'neo-brutalism', name: 'Neo Brutalism', group: 'Design Standards & Morphism', isDark: false, surface: Color(0xFFFFFDF0), canvas: Color(0xFFFCF4E9), primary: Color(0xFFF03C0F), secondary: Color(0xFF9E2E57), accent: Color(0xFF0D8C8C), content: Color(0xFF111312)),
    AppThemeInfo(id: 'neu', name: 'Neu', group: 'Design Standards & Morphism', isDark: true, surface: Color(0xFF2F3440), canvas: Color(0xFF2A2F3A), primary: Color(0xFF22D3EE), secondary: Color(0xFF60A5FA), accent: Color(0xFF6EE7F9), content: Color(0xFFEDF1F8)),
    AppThemeInfo(id: 'glass-light', name: 'Glass Light', group: 'Design Standards & Morphism', isDark: false, surface: Color(0xFFFFFFFF), canvas: Color(0xFFF5F7F8), primary: Color(0xFF007AFF), secondary: Color(0xFFAF52DE), accent: Color(0xFFFF375F), content: Color(0xFF1D1D1F)),
    AppThemeInfo(id: 'glass-dark', name: 'Glass Dark', group: 'Design Standards & Morphism', isDark: true, surface: Color(0xFF1E1E1E), canvas: Color(0xFF2A2A2A), primary: Color(0xFF0A84FF), secondary: Color(0xFFBF5AF2), accent: Color(0xFFFF375F), content: Color(0xFFF5F5F7)),
    AppThemeInfo(id: 'aubergine-light', name: 'Aubergine Light', group: 'Brands & Ecosystem', isDark: false, surface: Color(0xFFF7F7F7), canvas: Color(0xFFFFFFFF), primary: Color(0xFFE95420), secondary: Color(0xFFEDE6EB), accent: Color(0xFF5E2750), content: Color(0xFF333333)),
    AppThemeInfo(id: 'aubergine-dark', name: 'Aubergine Dark', group: 'Brands & Ecosystem', isDark: true, surface: Color(0xFF1E1E1E), canvas: Color(0xFF2C001E), primary: Color(0xFFE95420), secondary: Color(0xFF382233), accent: Color(0xFFE95420), content: Color(0xFFDFDBD2)),
    AppThemeInfo(id: 'one-dark-pro', name: 'One Dark Pro', group: 'Brands & Ecosystem', isDark: true, surface: Color(0xFF282C34), canvas: Color(0xFF21252B), primary: Color(0xFF61AFEF), secondary: Color(0xFF98C379), accent: Color(0xFFC678DD), content: Color(0xFFABB2BF)),
    AppThemeInfo(id: 'one-light-pro', name: 'One Light Pro', group: 'Brands & Ecosystem', isDark: false, surface: Color(0xFFFAFAFA), canvas: Color(0xFFF0F0F0), primary: Color(0xFF4078F2), secondary: Color(0xFF50A14F), accent: Color(0xFFA626A4), content: Color(0xFF383A42)),
    AppThemeInfo(id: 'monokai', name: 'Monokai', group: 'Brands & Ecosystem', isDark: true, surface: Color(0xFF272822), canvas: Color(0xFF1E1F1C), primary: Color(0xFFF92672), secondary: Color(0xFFAE81FF), accent: Color(0xFFA6E22E), content: Color(0xFFF8F8F2)),
    AppThemeInfo(id: 'dracula', name: 'Dracula', group: 'Brands & Ecosystem', isDark: true, surface: Color(0xFF282A36), canvas: Color(0xFF21222C), primary: Color(0xFFFF79C6), secondary: Color(0xFFBD93F9), accent: Color(0xFFFFB86C), content: Color(0xFFF8F8F2)),
    AppThemeInfo(id: 'abyssal-monarch', name: 'Abyssal Monarch', group: 'Atmospheric & Signature', isDark: true, surface: Color(0xFF030712), canvas: Color(0xFF060D1F), primary: Color(0xFFC084FC), secondary: Color(0xFF9333EA), accent: Color(0xFFD8B4FE), content: Color(0xFFFAF5FF)),
    AppThemeInfo(id: 'desert-alchemy', name: 'Desert Alchemy', group: 'Atmospheric & Signature', isDark: true, surface: Color(0xFF030A05), canvas: Color(0xFF06150B), primary: Color(0xFF10B981), secondary: Color(0xFF059669), accent: Color(0xFFF59E0B), content: Color(0xFFFFFFFF)),
  ];

  static AppThemeInfo byId(String id, {List<AppThemeInfo> custom = const []}) {
    for (final t in custom) {
      if (t.id == id) return t;
    }
    return all.firstWhere(
      (t) => t.id == id,
      orElse: () => all.first,
    );
  }

  static Color? parseHex(String text) {
    final digits = text.trim().replaceFirst('#', '');
    if (digits.length != 6) return null;
    final parsed = int.tryParse(digits, radix: 16);
    if (parsed == null) return null;
    return Color(0xFF000000 | parsed);
  }

  static String toHex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}
