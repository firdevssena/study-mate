import 'package:material_ui/material_ui.dart';

/// Warm cream + sage green. Text/primary pairs are chosen for WCAG AA
/// contrast (≥ 4.5:1) in both light and dark mode.
abstract final class AppColors {
  static const cream = Color(0xFFFBF6EC);
  static const creamDeep = Color(0xFFF2E9D8);
  static const sage = Color(0xFF4A7559); // white text on it: ~5.3:1
  static const sageLight = Color(0xFFA9CBB3);
  static const terracotta = Color(0xFFB8613A);
  static const ink = Color(0xFF2E2A24);

  static const night = Color(0xFF1B211D);
  static const nightSurface = Color(0xFF252D28);
  static const nightInk = Color(0xFFEDE7DA);
}

abstract final class AppTheme {
  static ThemeData light() => _build(
        ColorScheme.fromSeed(
          seedColor: AppColors.sage,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.sage,
          onPrimary: Colors.white,
          secondary: AppColors.terracotta,
          onSecondary: Colors.white,
          surface: AppColors.cream,
          onSurface: AppColors.ink,
          surfaceContainerHighest: AppColors.creamDeep,
        ),
      );

  static ThemeData dark() => _build(
        ColorScheme.fromSeed(
          seedColor: AppColors.sage,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.sageLight,
          onPrimary: AppColors.night,
          secondary: const Color(0xFFE2A07F),
          surface: AppColors.night,
          onSurface: AppColors.nightInk,
          surfaceContainerHighest: AppColors.nightSurface,
        ),
      );

  static ThemeData _build(ColorScheme scheme) => ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: scheme.surface,
        // Large touch targets everywhere (≥ 48 dp).
        materialTapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(64, 56),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28)),
            textStyle:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(64, 56),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28)),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: scheme.surfaceContainerHighest,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      );
}
