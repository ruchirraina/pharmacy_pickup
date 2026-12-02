@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacy_pickup/domain/models/cart_item.dart';
import 'package:pharmacy_pickup/presentation/features/auth/views/sign_in_screen.dart';
import 'package:pharmacy_pickup/presentation/features/cart/views/cart_screen.dart';
import 'package:pharmacy_pickup/presentation/features/catalogue/views/catalogue_screen.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

void main() {
  group('Golden Tests', () {
    testWidgets('SignInScreen light golden', (tester) async {
      await tester.binding.setSurfaceSize(const Size(412, 892));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        buildTestHarness(home: const SignInScreen()),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/sign_in_light.png'),
      );
    });

    testWidgets('CatalogueScreen light golden', (tester) async {
      await tester.binding.setSurfaceSize(const Size(412, 892));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        buildTestHarness(home: const CatalogueScreen()),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/catalogue_light.png'),
      );
    });

    testWidgets('CartScreen dark golden', (tester) async {
      await tester.binding.setSurfaceSize(const Size(412, 892));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final cartRepo = FakeCartRepository(
        initialItems: [
          CartItem(product: sampleProducts[0], quantity: 2),
          CartItem(product: sampleProducts[1], quantity: 1),
        ],
      );

      await tester.pumpWidget(
        buildTestHarness(
          home: const CartScreen(),
          cartRepo: cartRepo,
          themeMode: ThemeMode.dark,
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/cart_dark.png'),
      );
    });
  });
}
