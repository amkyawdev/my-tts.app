import 'package:flutter/material.dart';

abstract final class T {
  static const accent = Color(0xFF4F46E5);
  static const accentSoft = Color(0xFFEEF0FF);
  static const accentDark = Color(0xFF9A9BFF);
  static const teal = Color(0xFF0E9F8F);
  static const amber = Color(0xFFB45309);
  static const danger = Color(0xFFDC2626);

  static const lightBg = Color(0xFFFAFAFB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSunken = Color(0xFFF3F4F7);
  static const lightBorder = Color(0xFFE4E5EA);

  static const darkBg = Color(0xFF0A0B0D);
  static const darkSurface = Color(0xFF131519);
  static const darkSunken = Color(0xFF1A1D23);
  static const darkBorder = Color(0xFF24272E);

  static const radius = 16.0;
  static const radiusSm = 10.0;
  static const maxWidth = 1180.0;
  static const gutter = 24.0;
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static const _fallback = <String>[
    'NotoSansMyanmar',
    'Inter',
    'Noto Sans Myanmar',
    'Padauk',
    'Myanmar Text',
    'Roboto',
    'system-ui',
  ];

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: T.accent,
      brightness: b,
    ).copyWith(
      primary: isDark ? T.accentDark : T.accent,
      secondary: T.teal,
      error: T.danger,
      surface: isDark ? T.darkSurface : T.lightSurface,
      surfaceContainerHighest: isDark ? T.darkSunken : T.lightSunken,
      outlineVariant: isDark ? T.darkBorder : T.lightBorder,
    );

    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      brightness: b,
      // CanvasKit does not resolve fontFamilyFallback reliably on web, so the
      // Burmese face is the primary family and Latin falls through to it too.
      fontFamily: 'NotoSansMyanmar',
      fontFamilyFallback: _fallback,
    );
    final text = base.textTheme
        .apply(
          fontFamily: 'NotoSansMyanmar',
          fontFamilyFallback: _fallback,
          bodyColor: isDark ? const Color(0xFFE9EAEE) : const Color(0xFF15161A),
          displayColor: isDark ? const Color(0xFFF5F6F8) : const Color(0xFF0B0C0F),
        )
        .copyWith(
          displaySmall: base.textTheme.displaySmall?.copyWith(
            fontSize: 44,
            height: 1.08,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.2,
          ),
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontSize: 30,
            height: 1.15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 14.5, height: 1.55),
          bodySmall: base.textTheme.bodySmall?.copyWith(
            fontSize: 12.5,
            height: 1.45,
            color: isDark ? const Color(0xFF9AA0AC) : const Color(0xFF646974),
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        );

    return base.copyWith(
      scaffoldBackgroundColor: isDark ? T.darkBg : T.lightBg,
      textTheme: text,
      dividerTheme: DividerThemeData(
        color: isDark ? T.darkBorder : T.lightBorder,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isDark ? T.darkSurface : T.lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(T.radius),
          side: BorderSide(color: isDark ? T.darkBorder : T.lightBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? T.darkSunken : const Color(0xFFFCFCFD),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(T.radiusSm),
          borderSide: BorderSide(color: isDark ? T.darkBorder : T.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(T.radiusSm),
          borderSide: BorderSide(color: isDark ? T.darkBorder : T.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(T.radiusSm),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        hintStyle: TextStyle(
          color: isDark ? const Color(0xFF6C7280) : const Color(0xFF9AA0AC),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          side: BorderSide(color: isDark ? T.darkBorder : T.lightBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 4,
        activeTrackColor: scheme.primary,
        thumbColor: scheme.primary,
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? T.darkSunken : T.lightSunken,
        side: BorderSide(color: isDark ? T.darkBorder : T.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: isDark ? const Color(0xFFE9EAEE) : const Color(0xFF15161A),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark ? T.darkSurface : T.lightSurface,
        indicatorColor: isDark ? const Color(0xFF23262F) : T.accentSoft,
        selectedIconTheme: IconThemeData(color: scheme.primary, size: 21),
        unselectedIconTheme: IconThemeData(
          color: isDark ? const Color(0xFF8B919D) : const Color(0xFF6B7280),
          size: 21,
        ),
        selectedLabelTextStyle: TextStyle(
          color: scheme.primary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: isDark ? const Color(0xFF8B919D) : const Color(0xFF6B7280),
          fontSize: 12,
        ),
      ),
    );
  }
}

extension ThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get border => isDark ? T.darkBorder : T.lightBorder;
  Color get sunken => isDark ? T.darkSunken : T.lightSunken;
  Color get muted => isDark ? const Color(0xFF9AA0AC) : const Color(0xFF646974);
}
