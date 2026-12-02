import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/cart_repository_impl.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/repositories/reservation_repository_impl.dart';
import '../../data/services/local_database_service.dart';
import '../../data/services/pharmacy_api_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/repositories/reservation_repository.dart';

final localDatabaseServiceProvider = Provider<LocalDatabaseService>((ref) {
  final db = LocalDatabaseService();
  ref.onDispose(db.close);
  return db;
});

final pharmacyApiServiceProvider = Provider<PharmacyApiService>((ref) {
  return PharmacyApiService();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    apiService: ref.watch(pharmacyApiServiceProvider),
    localDatabaseService: ref.watch(localDatabaseServiceProvider),
  );
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(
    apiService: ref.watch(pharmacyApiServiceProvider),
    localDatabaseService: ref.watch(localDatabaseServiceProvider),
  );
});

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepositoryImpl(
    localDatabaseService: ref.watch(localDatabaseServiceProvider),
  );
});

final reservationRepositoryProvider = Provider<ReservationRepository>((ref) {
  return ReservationRepositoryImpl(
    apiService: ref.watch(pharmacyApiServiceProvider),
    localDatabaseService: ref.watch(localDatabaseServiceProvider),
  );
});

/// Manages the active English/Hindi locale and persists it in SQLite.
class LocaleController extends StateNotifier<Locale> {
  LocaleController(this._localDb, {Locale initialLocale = const Locale('en')})
      : super(initialLocale);

  final LocalDatabaseService _localDb;

  Future<void> loadSavedLocale() async {
    final code = await _localDb.getPreference('locale');
    if (code == 'hi' || code == 'en') {
      state = Locale(code!);
    }
  }

  Future<void> toggleLocale() async {
    final next = state.languageCode == 'en'
        ? const Locale('hi')
        : const Locale('en');
    state = next;
    await _localDb.setPreference('locale', next.languageCode);
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await _localDb.setPreference('locale', locale.languageCode);
  }
}

final localeControllerProvider =
    StateNotifierProvider<LocaleController, Locale>((ref) {
  final db = ref.watch(localDatabaseServiceProvider);
  final controller = LocaleController(db);
  controller.loadSavedLocale();
  return controller;
});

/// Manages light/dark theme mode and persists the preference in SQLite.
class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this._localDb, {ThemeMode initialMode = ThemeMode.system})
      : super(initialMode);

  final LocalDatabaseService _localDb;

  Future<void> loadSavedThemeMode() async {
    final saved = await _localDb.getPreference('theme_mode');
    if (saved == 'light') {
      state = ThemeMode.light;
    } else if (saved == 'dark') {
      state = ThemeMode.dark;
    } else if (saved == 'system') {
      state = ThemeMode.system;
    }
  }

  Future<void> toggleTheme(Brightness currentPlatformBrightness) async {
    final isCurrentlyDark = state == ThemeMode.dark ||
        (state == ThemeMode.system &&
            currentPlatformBrightness == Brightness.dark);
    final next = isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;
    state = next;
    await _localDb.setPreference('theme_mode', next.name);
  }
}

final themeModeControllerProvider =
    StateNotifierProvider<ThemeModeController, ThemeMode>((ref) {
  final db = ref.watch(localDatabaseServiceProvider);
  final controller = ThemeModeController(db);
  controller.loadSavedThemeMode();
  return controller;
});
