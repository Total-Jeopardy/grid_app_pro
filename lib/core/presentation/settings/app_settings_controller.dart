import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../storage/app_kv_store.dart';
import '../../storage/storage_providers.dart';
import 'app_settings.dart';

class AppSettingsController extends Notifier<AppSettings> {
  AppKvStore get _kvStore => ref.read(appKvStoreProvider);

  static const _themeValueSystem = 'system';
  static const _themeValueLight = 'light';
  static const _themeValueDark = 'dark';

  @override
  AppSettings build() {
    unawaited(_loadThemeMode());
    return AppSettings.defaults;
  }

  Future<void> _loadThemeMode() async {
    final stored = await _kvStore.getString(kThemeModeKey);
    final parsed = _stringToThemeMode(stored);
    if (parsed != null && parsed != state.themeMode) {
      state = state.copyWith(themeMode: parsed);
    }
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    unawaited(_kvStore.setString(kThemeModeKey, _themeModeToString(mode)));
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return _themeValueLight;
      case ThemeMode.dark:
        return _themeValueDark;
      case ThemeMode.system:
        return _themeValueSystem;
    }
  }

  ThemeMode? _stringToThemeMode(String? value) {
    switch (value) {
      case _themeValueLight:
        return ThemeMode.light;
      case _themeValueDark:
        return ThemeMode.dark;
      case _themeValueSystem:
        return ThemeMode.system;
      default:
        return null;
    }
  }
}
