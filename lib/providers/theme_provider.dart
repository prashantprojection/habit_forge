import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/services/local_storage_service.dart';
import 'package:habit_forge/providers/storage_provider.dart';

final themeNotifierProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  final localStorageService = ref.watch(localStorageServiceProvider);
  return ThemeNotifier(localStorageService);
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier(this._localStorageService) : super(ThemeMode.light) {
    _loadTheme();
  }

  final LocalStorageService _localStorageService;

  Future<void> _loadTheme() async {
    final themeMode = await _localStorageService.getThemeMode();
    if (themeMode == 'dark') {
      state = ThemeMode.dark;
    } else {
      state = ThemeMode.light;
    }
  }

  void toggleTheme() {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _localStorageService.setThemeMode(state == ThemeMode.dark ? 'dark' : 'light');
  }
}

class AppTheme {
  static final lightTheme = ThemeData(
    primarySwatch: Colors.teal,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    scaffoldBackgroundColor: Colors.grey[50],
    cardColor: Colors.white,
    dividerColor: Colors.grey[200],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.grey[50],
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.grey[800]),
      titleTextStyle: TextStyle(
        color: Colors.grey[800],
        fontWeight: FontWeight.bold,
        fontSize: 20,
      ),
    ),
  );

  static final darkTheme = ThemeData(
    primarySwatch: Colors.teal,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    scaffoldBackgroundColor: Colors.grey[900],
    cardColor: Colors.grey[800],
    dividerColor: Colors.grey[700],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.grey[900],
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      titleTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 20,
      ),
    ),
    brightness: Brightness.dark,
  );
}
