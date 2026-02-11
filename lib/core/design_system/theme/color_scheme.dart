import 'package:flutter/material.dart';

class AppColorSchemes {
  static ColorScheme light() {
    return ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: Brightness.light,
    );
  }

  static ColorScheme dark() {
    return ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: Brightness.dark,
    );
  }
}
