import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacy_pickup/data/services/local_database_service.dart';
import 'package:pharmacy_pickup/l10n/app_localizations.dart';
import 'package:pharmacy_pickup/presentation/core/providers.dart';
import 'package:pharmacy_pickup/presentation/core/theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'fakes.dart';

/// Builds a localized Material 3 test harness backed by in-memory SQLite + fakes.
Widget buildTestHarness({
  required Widget home,
  FakeAuthRepository? authRepo,
  FakeProductRepository? productRepo,
  FakeCartRepository? cartRepo,
  FakeReservationRepository? reservationRepo,
  ThemeMode themeMode = ThemeMode.light,
  Locale locale = const Locale('en'),
}) {
  sqfliteFfiInit();
  final localDb = LocalDatabaseService(
    databaseFactory: databaseFactoryFfi,
    databasePath: inMemoryDatabasePath,
  );

  return ProviderScope(
    overrides: [
      localDatabaseServiceProvider.overrideWith((ref) {
        ref.onDispose(localDb.close);
        return localDb;
      }),
      authRepositoryProvider.overrideWithValue(authRepo ?? FakeAuthRepository()),
      productRepositoryProvider
          .overrideWithValue(productRepo ?? FakeProductRepository()),
      cartRepositoryProvider.overrideWithValue(cartRepo ?? FakeCartRepository()),
      reservationRepositoryProvider
          .overrideWithValue(reservationRepo ?? FakeReservationRepository()),
      localeControllerProvider
          .overrideWith((ref) => LocaleController(localDb, initialLocale: locale)),
      themeModeControllerProvider.overrideWith(
        (ref) => ThemeModeController(localDb, initialMode: themeMode),
      ),
    ],
    child: Consumer(
      builder: (context, ref, _) {
        final activeLocale = ref.watch(localeControllerProvider);
        final activeThemeMode = ref.watch(themeModeControllerProvider);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: activeThemeMode,
          locale: activeLocale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        );
      },
    ),
  );
}
