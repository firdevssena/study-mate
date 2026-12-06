import 'package:material_ui/material_ui.dart';

/// A colour theme: an accent with matching paper and night tones. Text and
/// accent pairs keep WCAG AA contrast (≥ 4.5:1) in light and dark mode.
enum AppPalette {
  sage(
    primary: Color(0xFF4A7559),
    primaryLight: Color(0xFFA9CBB3),
    secondary: Color(0xFFB8613A),
    paper: Color(0xFFFBF6EC),
    paperDeep: Color(0xFFF2E9D8),
    night: Color(0xFF1B211D),
    nightSurface: Color(0xFF252D28),
  ),
  lavender(
    primary: Color(0xFF6A5A96),
    primaryLight: Color(0xFFC9BCEB),
    secondary: Color(0xFFB4606E),
    paper: Color(0xFFF9F6FC),
    paperDeep: Color(0xFFECE6F5),
    night: Color(0xFF1D1B25),
    nightSurface: Color(0xFF292634),
  ),
  ocean(
    primary: Color(0xFF2D6A8C),
    primaryLight: Color(0xFFA5CFE4),
    secondary: Color(0xFFB9692F),
    paper: Color(0xFFF4F8FA),
    paperDeep: Color(0xFFE1ECF2),
    night: Color(0xFF17212A),
    nightSurface: Color(0xFF212D38),
  ),
  rose(
    primary: Color(0xFFA04C66),
    primaryLight: Color(0xFFF1B6C6),
    secondary: Color(0xFF5E8050),
    paper: Color(0xFFFCF6F5),
    paperDeep: Color(0xFFF4E4E5),
    night: Color(0xFF251A1E),
    nightSurface: Color(0xFF31242A),
  ),
  amber(
    primary: Color(0xFF8C5A12),
    primaryLight: Color(0xFFF0CA8C),
    secondary: Color(0xFF4A7559),
    paper: Color(0xFFFBF7EE),
    paperDeep: Color(0xFFF3EAD4),
    night: Color(0xFF221D15),
    nightSurface: Color(0xFF2E281E),
  );

  const AppPalette({
    required this.primary,
    required this.primaryLight,
    required this.secondary,
    required this.paper,
    required this.paperDeep,
    required this.night,
    required this.nightSurface,
  });
  final Color primary, primaryLight, secondary, paper, paperDeep;
  final Color night, nightSurface;

  /// The palette in use; set by the app when settings change, so painters
  /// and the few places without a BuildContext follow it.
  static AppPalette current = AppPalette.sage;
}

/// Shortcuts into the current palette (the original sage + cream names).
abstract final class AppColors {
  static Color get cream => AppPalette.current.paper;
  static Color get creamDeep => AppPalette.current.paperDeep;
  static Color get sage => AppPalette.current.primary;
  static Color get sageLight => AppPalette.current.primaryLight;
  static Color get terracotta => AppPalette.current.secondary;
  static const ink = Color(0xFF2E2A24);

  static Color get night => AppPalette.current.night;
  static Color get nightSurface => AppPalette.current.nightSurface;
  static const nightInk = Color(0xFFEDE7DA);
}

abstract final class AppTheme {
  static ThemeData light([AppPalette? p]) {
    final c = p ?? AppPalette.current;
    return _build(
      ColorScheme.fromSeed(
        seedColor: c.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: c.primary,
        onPrimary: Colors.white,
        secondary: c.secondary,
        onSecondary: Colors.white,
        surface: c.paper,
        onSurface: AppColors.ink,
        surfaceContainerHighest: c.paperDeep,
      ),
    );
  }

  static ThemeData dark([AppPalette? p]) {
    final c = p ?? AppPalette.current;
    return _build(
      ColorScheme.fromSeed(
        seedColor: c.primary,
        brightness: Brightness.dark,
      ).copyWith(
        primary: c.primaryLight,
        onPrimary: c.night,
        secondary: Color.lerp(c.secondary, Colors.white, 0.35),
        surface: c.night,
        onSurface: AppColors.nightInk,
        surfaceContainerHighest: c.nightSurface,
      ),
    );
  }

  static ThemeData _build(ColorScheme scheme) => ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    // Large touch targets everywhere (≥ 48 dp).
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}
