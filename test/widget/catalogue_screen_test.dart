import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacy_pickup/presentation/features/catalogue/views/catalogue_screen.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

void main() {
  group('CatalogueScreen Widget Tests', () {
    testWidgets(
        'pull-to-refresh failure keeps cached products and shows snackbar',
        (tester) async {
      final repo = FakeProductRepository();
      await tester.pumpWidget(
        buildTestHarness(
          home: const CatalogueScreen(),
          productRepo: repo,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Paracetamol 500 mg Tablets'), findsOneWidget);

      repo.shouldThrow = true;
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.text('Paracetamol 500 mg Tablets'), findsOneWidget);
      expect(
        find.text('Could not refresh catalogue. Showing saved products.'),
        findsOneWidget,
      );
    });
  });
}
