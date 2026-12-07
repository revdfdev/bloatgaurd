// GetMaterialApp (get ^4.7.3) uses flutter/material.dart ThemeData and MaterialLocalizations.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'theme_catalog.dart';

/// Semantic colors for package safety flags in light and dark themes.
@immutable
class SafetyColors extends ThemeExtension<SafetyColors> {
  const SafetyColors({
    required this.recommended,
    required this.safe,
    required this.caution,
    required this.unsafe,
  });

  final Color recommended;
  final Color safe;
  final Color caution;
  final Color unsafe;

  static const light = SafetyColors(
    recommended: Color(0xFF1B6E3A),
    safe: Color(0xFF0E6BA8),
    caution: Color(0xFFB45309),
    unsafe: Color(0xFFB91C1C),
  );

  static const dark = SafetyColors(
    recommended: Color(0xFF4ADE80),
    safe: Color(0xFF60A5FA),
    caution: Color(0xFFFBBF24),
    unsafe: Color(0xFFF87171),
  );

  @override
  SafetyColors copyWith({
    Color? recommended,
    Color? safe,
    Color? caution,
    Color? unsafe,
  }) {
    return SafetyColors(
      recommended: recommended ?? this.recommended,
      safe: safe ?? this.safe,
      caution: caution ?? this.caution,
      unsafe: unsafe ?? this.unsafe,
    );
  }

  @override
  SafetyColors lerp(ThemeExtension<SafetyColors>? other, double t) {
    if (other is! SafetyColors) return this;
    return SafetyColors(
      recommended: Color.lerp(recommended, other.recommended, t)!,
      safe: Color.lerp(safe, other.safe, t)!,
      caution: Color.lerp(caution, other.caution, t)!,
      unsafe: Color.lerp(unsafe, other.unsafe, t)!,
    );
  }
}

class AppTheme {
  static ThemeData buildTheme(String themeId) =>
      buildThemeInfo(ThemeCatalog.byId(themeId));

  static ThemeData buildThemeInfo(AppThemeInfo info) {
    final brightness = info.isDark ? Brightness.dark : Brightness.light;
    final onPrimary =
        info.primary.computeLuminance() > 0.45 ? Colors.black : Colors.white;
    final onSecondary =
        info.secondary.computeLuminance() > 0.45 ? Colors.black : Colors.white;
    final surfaceLow = Color.lerp(info.canvas, info.surface, 0.55)!;
    final surfaceHigh = Color.lerp(info.surface, info.content, 0.07)!;
    final surfaceHighest = Color.lerp(info.surface, info.content, 0.13)!;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: info.primary,
      onPrimary: onPrimary,
      primaryContainer: info.primary.withValues(alpha: 0.18),
      onPrimaryContainer: info.primary,
      secondary: info.secondary,
      onSecondary: onSecondary,
      secondaryContainer: info.secondary.withValues(alpha: 0.18),
      onSecondaryContainer: info.secondary,
      tertiary: info.accent,
      onTertiary:
          info.accent.computeLuminance() > 0.45 ? Colors.black : Colors.white,
      tertiaryContainer: info.accent.withValues(alpha: 0.18),
      onTertiaryContainer: info.accent,
      error: info.isDark ? const Color(0xFFF87171) : const Color(0xFFB91C1C),
      onError: info.isDark ? Colors.black : Colors.white,
      surface: info.surface,
      onSurface: info.content,
      onSurfaceVariant: info.content.withValues(alpha: 0.72),
      surfaceContainerLowest: info.canvas,
      surfaceContainerLow: surfaceLow,
      surfaceContainer: info.surface,
      surfaceContainerHigh: surfaceHigh,
      surfaceContainerHighest: surfaceHighest,
      outline: info.content.withValues(alpha: 0.28),
      outlineVariant: info.content.withValues(alpha: 0.16),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: info.content,
      onInverseSurface: info.surface,
      inversePrimary: info.primary,
    );

    final isNeoBrutalism = info.id == 'neo-brutalism';

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: info.canvas,
      canvasColor: info.canvas,
      dividerColor: info.content.withValues(alpha: 0.14),
      cardTheme: CardThemeData(
        color: info.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(isNeoBrutalism ? 6 : 12),
          side: isNeoBrutalism
              ? BorderSide(color: info.content, width: 1.5)
              : BorderSide.none,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: info.surface,
        foregroundColor: info.content,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: info.surface,
        indicatorColor: info.primary.withValues(alpha: 0.20),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? info.primary
                : info.content.withValues(alpha: 0.70),
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? info.primary
                : info.content.withValues(alpha: 0.70),
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: info.surface,
        indicatorColor: info.primary.withValues(alpha: 0.20),
        selectedIconTheme: IconThemeData(color: info.primary),
        unselectedIconTheme:
            IconThemeData(color: info.content.withValues(alpha: 0.70)),
        selectedLabelTextStyle:
            TextStyle(color: info.primary, fontWeight: FontWeight.w600),
        unselectedLabelTextStyle:
            TextStyle(color: info.content.withValues(alpha: 0.70)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceLow,
        selectedColor: info.primary.withValues(alpha: 0.20),
        checkmarkColor: info.primary,
        side: BorderSide(
          color: info.content.withValues(alpha: isNeoBrutalism ? 0.85 : 0.20),
        ),
        labelStyle: TextStyle(color: info.content, fontSize: 12),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: info.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isNeoBrutalism ? 6 : 10),
          borderSide: BorderSide(color: info.content.withValues(alpha: 0.25)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isNeoBrutalism ? 6 : 10),
          borderSide: BorderSide(color: info.content.withValues(alpha: 0.22)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isNeoBrutalism ? 6 : 10),
          borderSide: BorderSide(color: info.primary, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: info.surface,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: info.surface,
        surfaceTintColor: Colors.transparent,
      ),
      extensions: [
        info.isDark ? SafetyColors.dark : SafetyColors.light,
      ],
    );
  }
}
