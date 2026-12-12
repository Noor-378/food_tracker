import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

class MainColorOption {
  const MainColorOption(this.nameKey, this.color);

  final String nameKey;
  final Color color;
}

abstract final class AppTheme {
  static const Color defaultSeed = Color(0xFF2E7D32);

  static const List<MainColorOption> presets = [
    MainColorOption('color_green', Color(0xFF2E7D32)),
    MainColorOption('color_teal', Color(0xFF00897B)),
    MainColorOption('color_blue', Color(0xFF1E88E5)),
    MainColorOption('color_indigo', Color(0xFF3949AB)),
    MainColorOption('color_purple', Color(0xFF8E24AA)),
    MainColorOption('color_pink', Color(0xFFD81B60)),
    MainColorOption('color_orange', Color(0xFFF4511E)),
    MainColorOption('color_brown', Color(0xFF6D4C41)),
  ];

  static final ThemeData light = lightFor(defaultSeed);
  static final ThemeData dark = darkFor(defaultSeed);

  static final Map<int, ThemeData> _cache = {};

  static ThemeData lightFor(Color seed) => _cached(seed, Brightness.light);

  static ThemeData darkFor(Color seed) => _cached(seed, Brightness.dark);

  static bool isPreset(Color color) => presets.any((option) => option.color.toARGB32() == color.toARGB32());

  static ThemeData _cached(Color seed, Brightness brightness) {
    final key = seed.toARGB32() ^ (brightness == Brightness.dark ? 1 << 31 : 0);
    return _cache.putIfAbsent(
      key,
      () => _build(brightness, brightness == Brightness.dark ? AppColors.dark : AppColors.light, seed),
    );
  }

  static ThemeData _build(Brightness brightness, AppColors appColors, Color seed) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radius));
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [appColors],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: shape,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.radius)),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: shape,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        indicatorColor: scheme.secondaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
