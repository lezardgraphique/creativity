import 'package:material_ui/material_ui.dart';

/// Palette de l'univers néon LZG.
abstract final class Neon {
  static const Color pink = Color(0xFFFF2D95);
  static const Color cyan = Color(0xFF00E5FF);
  static const Color violet = Color(0xFF9B5CFF);
  static const Color background = Color(0xFF0B0B14);
  static const Color surface = Color(0xFF14142A);
  static const Color surfaceHigh = Color(0xFF1E1E3A);
  static const Color outline = Color(0xFF2E2E52);
  static const Color text = Color(0xFFF2F2FA);
  static const Color muted = Color(0xFFA0A0C0);
  static const Color danger = Color(0xFFFF5A6E);

  /// Halo lumineux discret autour d'un élément actif.
  static List<BoxShadow> glow(Color color, {double strength = 1}) => [
    BoxShadow(
      color: color.withValues(alpha: 0.45 * strength),
      blurRadius: 14 * strength,
    ),
    BoxShadow(
      color: color.withValues(alpha: 0.18 * strength),
      blurRadius: 32 * strength,
    ),
  ];

  /// Style de titre avec une lueur rose.
  static TextStyle title(double size) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: text,
    letterSpacing: 0.4,
    shadows: [Shadow(color: pink.withValues(alpha: 0.6), blurRadius: 12)],
  );

  static ThemeData theme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: pink,
      brightness: Brightness.dark,
    ).copyWith(
      primary: pink,
      onPrimary: const Color(0xFF14001F),
      secondary: cyan,
      onSecondary: const Color(0xFF001A1F),
      tertiary: violet,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
      outline: outline,
      error: danger,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: surface,
      dividerTheme: const DividerThemeData(color: outline, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: title(22),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        dragHandleColor: pink,
        showDragHandle: true,
      ),
      dialogTheme: const DialogThemeData(backgroundColor: surfaceHigh),
      cardTheme: CardThemeData(
        color: surfaceHigh,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: outline),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surfaceHigh,
        contentTextStyle: TextStyle(color: text),
        behavior: SnackBarBehavior.floating,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: pink,
        foregroundColor: Color(0xFF14001F),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: pink,
        thumbColor: pink,
        inactiveTrackColor: outline,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: muted,
        textColor: text,
        selectedColor: pink,
        selectedTileColor: Color(0x26FF2D95),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: cyan, width: 1.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cyan,
          side: const BorderSide(color: outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(0, 48),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: pink,
          foregroundColor: const Color(0xFF14001F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(0, 48),
        ),
      ),
    );
  }
}
