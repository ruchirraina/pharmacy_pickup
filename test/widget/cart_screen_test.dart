import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacy_pickup/domain/models/cart_item.dart';
import 'package:pharmacy_pickup/presentation/features/cart/views/cart_screen.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

void main() {
  group('CartScreen Widget Tests', () {
    testWidgets('shows empty state when cart has no items', (tester) async {
      await tester.pumpWidget(
        buildTestHarness(
          home: const CartScreen(),
          cartRepo: FakeCartRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your pickup cart is empty'), findsOneWidget);
      expect(find.text('Browse Catalogue'), findsOneWidget);
    });

    testWidgets('updates item quantities, recalculates ₹ total, and removes item',
        (tester) async {
      final paracetamol = sampleProducts[0]; // ₹32
      final cartRepo = FakeCartRepository(
        initialItems: [CartItem(product: paracetamol, quantity: 2)],
      );

      await tester.pumpWidget(
        buildTestHarness(
          home: const CartScreen(),
          cartRepo: cartRepo,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Paracetamol 500 mg Tablets'), findsOneWidget);
      expect(find.text('₹64'), findsWidgets);

      // Increment quantity from 2 -> 3 (₹96).
      await tester.tap(find.byKey(Key('increment-${paracetamol.id}')));
      await tester.pumpAndSettle();
      expect(find.text('3'), findsOneWidget);
      expect(find.text('₹96'), findsWidgets);

      // Decrement quantity from 3 -> 2 (₹64).
      await tester.tap(find.byKey(Key('decrement-${paracetamol.id}')));
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);
      expect(find.text('₹64'), findsWidgets);

      // Remove item -> empty cart state appears.
      await tester.tap(find.byKey(Key('remove-${paracetamol.id}')));
      await tester.pumpAndSettle();
      expect(find.text('Your pickup cart is empty'), findsOneWidget);
    });
  });
}
