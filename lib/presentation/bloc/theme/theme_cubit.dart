import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final SharedPreferences preferences;
  static const _storageKey = 'is_dark_mode';

  ThemeCubit(this.preferences) : super(_readInitialMode(preferences));

  static ThemeMode _readInitialMode(SharedPreferences preferences) {
    final stored = preferences.getBool(_storageKey);
    if (stored == null) return ThemeMode.system;
    return stored ? ThemeMode.dark : ThemeMode.light;
  }

  void toggleTheme() {
    final isCurrentlyDark = state == ThemeMode.dark;
    final newMode = isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;
    preferences.setBool(_storageKey, !isCurrentlyDark);
    emit(newMode);
  }
}
