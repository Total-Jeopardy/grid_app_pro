import 'package:flutter/material.dart';

import 'color_scheme.dart';
import 'text_theme.dart';

class AppTheme {
  static ThemeData light() {
    final scheme = AppColorSchemes.light();
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: Brightness.light,
    );

    return base.copyWith(
      textTheme: AppTextThemes.base(base.textTheme),
    );
  }

  static ThemeData dark() {
    final scheme = AppColorSchemes.dark();
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: Brightness.dark,
    );

    return base.copyWith(
      textTheme: AppTextThemes.base(base.textTheme),
    );
  }
}
