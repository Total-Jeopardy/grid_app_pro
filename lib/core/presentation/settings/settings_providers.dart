import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_settings.dart';
import 'app_settings_controller.dart';

final appSettingsControllerProvider =
    NotifierProvider<AppSettingsController, AppSettings>(AppSettingsController.new);

final appThemeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(appSettingsControllerProvider).themeMode;
});
