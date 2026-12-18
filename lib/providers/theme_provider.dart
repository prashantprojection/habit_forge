import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/services/local_storage_service.dart';
import 'package:habit_forge/providers/storage_provider.dart';

enum ThemeVariant { classic, aurora, minimal }

class ThemeState {
  final ThemeMode mode;
  final ThemeVariant variant;

  const ThemeState({required this.mode, required this.variant});

  ThemeState copyWith({ThemeMode? mode, ThemeVariant? variant}) {
    return ThemeState(
      mode: mode ?? this.mode,
      variant: variant ?? this.variant,
    );
  }
}

final themeNotifierProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((
  ref,
) {
  final localStorageService = ref.watch(localStorageServiceProvider);
  return ThemeNotifier(localStorageService);
});

class ThemeNotifier extends StateNotifier<ThemeState> {
  ThemeNotifier(this._localStorageService)
    : super(
        const ThemeState(mode: ThemeMode.light, variant: ThemeVariant.classic),
      ) {
    _loadTheme();
  }

  final LocalStorageService _localStorageService;

  Future<void> _loadTheme() async {
    final themeMode = await _localStorageService.getThemeMode();
    final themeVariantString = await _localStorageService.getThemeVariant();

    final mode = themeMode == 'dark' ? ThemeMode.dark : ThemeMode.light;
    final variant = _parseThemeVariant(themeVariantString);

    state = ThemeState(mode: mode, variant: variant);
  }

  ThemeVariant _parseThemeVariant(String? variantString) {
    switch (variantString) {
      case 'aurora':
        return ThemeVariant.aurora;
      case 'minimal':
        return ThemeVariant.minimal;
      default:
        return ThemeVariant.classic;
    }
  }

  String _variantToString(ThemeVariant variant) {
    switch (variant) {
      case ThemeVariant.aurora:
        return 'aurora';
      case ThemeVariant.minimal:
        return 'minimal';
      case ThemeVariant.classic:
        return 'classic';
    }
  }

  void toggleTheme() {
    state = state.copyWith(
      mode: state.mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
    );
    _localStorageService.setThemeMode(
      state.mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  void setThemeVariant(ThemeVariant variant) {
    state = state.copyWith(variant: variant);
    _localStorageService.setThemeVariant(_variantToString(variant));
  }
}
