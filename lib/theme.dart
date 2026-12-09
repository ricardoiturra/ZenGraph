import 'package:flutter/material.dart';

/// ZenGraph visual language: pine green accents on paper-toned surfaces.
/// Buttons use saturated fills (not pale containers) and text keeps a high
/// contrast ratio against every surface.
class ZenGraphTheme {
  static const seed = Color(0xFF285B49);

  static const _ink = Color(0xFF16161D);
  static const _inkSoft = Color(0xFF4B4B5C);
  static const _line = Color(0xFFD8E0D5);
  static const _surface = Color(0xFFFFFFFF);

  static ColorScheme _lightScheme() => const ColorScheme.light(
    primary: seed,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFDCEBDF),
    onPrimaryContainer: Color(0xFF143B2D),
    secondary: Color(0xFF0F766E),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFCCFBF1),
    onSecondaryContainer: Color(0xFF04332F),
    tertiary: Color(0xFFB4532A),
    onTertiary: Colors.white,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    surface: _surface,
    onSurface: _ink,
    onSurfaceVariant: _inkSoft,
    surfaceContainerHighest: Color(0xFFE9EDE4),
    outline: Color(0xFF8A89A0),
    outlineVariant: _line,
    shadow: Color(0x1A101018),
    scrim: Color(0x80101018),
  );

  static ColorScheme _darkScheme() => const ColorScheme.dark(
    primary: Color(0xFFACD5BF),
    onPrimary: Color(0xFF153628),
    primaryContainer: Color(0xFF285341),
    onPrimaryContainer: Color(0xFFDDEEE0),
    secondary: Color(0xFF6FE0D2),
    onSecondary: Color(0xFF00332E),
    secondaryContainer: Color(0xFF0E4B45),
    onSecondaryContainer: Color(0xFFB6F5EC),
    tertiary: Color(0xFFFFB59A),
    onTertiary: Color(0xFF4C1A06),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    surface: Color(0xFF17171E),
    onSurface: Color(0xFFF1F0F7),
    onSurfaceVariant: Color(0xFFC6C4D6),
    surfaceContainerHighest: Color(0xFF26262F),
    outline: Color(0xFF8F8DA3),
    outlineVariant: Color(0xFF35343F),
    shadow: Color(0xFF000000),
    scrim: Color(0xCC000000),
  );

  static ThemeData light() =>
      _base(_lightScheme(), const Color(0xFFF5F4EB), 0.10);

  static ThemeData dark() =>
      _base(_darkScheme(), const Color(0xFF101916), 0.45);

  static ThemeData _base(
    ColorScheme scheme,
    Color scaffold,
    double shadowAlpha,
  ) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: scheme.onSurface),
        titleTextStyle: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: scheme.onSurface,
        ),
        secondaryLabelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: scheme.onPrimary,
        ),
        checkmarkColor: scheme.onPrimary,
        showCheckmark: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        extendedTextStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.primary,
          selectedForegroundColor: scheme.onPrimary,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.onSurface,
        contentTextStyle: TextStyle(
          color: scheme.surface,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
      ),
    );
  }
}

/// Paper colors used by page backgrounds and ink defaults.
class PaperColors {
  static const defaultInk = Color(0xFF1F1F29);
  static Color practiceSheet(bool dark) =>
      dark ? const Color(0xFF192521) : const Color(0xFFFFFCF4);
  static Color practiceGuide(bool dark) =>
      dark ? const Color(0xFFCEF0DB) : const Color(0xFF335747);
  static Color practiceFrame(bool dark) =>
      dark ? const Color(0xFF9BBCAB) : const Color(0xFF5D7867);
  static Color practiceGrid(bool dark) =>
      dark ? const Color(0xFF374B42) : const Color(0xFFDCE4DA);

  static Color sheet(bool dark) =>
      dark ? const Color(0xFF1D1D25) : Colors.white;
  static Color ink(bool dark) => dark ? const Color(0xFFE8E7F2) : defaultInk;
  static Color guide(bool dark) =>
      dark ? const Color(0xFF33323F) : const Color(0xFFE3E1EE);
}
