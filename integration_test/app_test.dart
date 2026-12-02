import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacy_pickup/app.dart';
import 'package:pharmacy_pickup/data/services/local_database_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'end-to-end pickup flow: sign in -> add product -> cart -> submit pickup -> appears in My Requests',
    (tester) async {
      // Ensure clean starting state even if a prior manual session exists on device.
      final localDb = LocalDatabaseService();
      await localDb.clearSession();
      await localDb.clearCart();
      await localDb.setPreference('locale', 'en');
      await localDb.close();

      await tester.pumpWidget(
        const ProviderScope(
          child: PharmacyPickupApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Sign in with demo credentials.
      await tester.enterText(
        find.byKey(const Key('signInEmailField')),
        'asha@jaipur.in',
      );
      await tester.enterText(
        find.byKey(const Key('signInPasswordField')),
        'jaipur123',
      );
      await tester.tap(find.byKey(const Key('signInSubmitButton')));
      await tester.pumpAndSettle();

      // 2. Add Paracetamol from Catalogue.
      expect(find.byKey(const Key('productCard-otc-001')), findsOneWidget);
      await tester.tap(find.byKey(const Key('quickAdd-otc-001')));
      await tester.pumpAndSettle();

      // 3. Navigate to Cart tab, dismiss any snackbar, and proceed to Pickup Form.
      await tester.tap(find.text('Cart'));
      await tester.pumpAndSettle();
      expect(find.text('Paracetamol 500 mg Tablets'), findsOneWidget);

      final proceedButton = find.byKey(const Key('proceedToPickupButton'));
      ScaffoldMessenger.of(tester.element(proceedButton)).hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.ensureVisible(proceedButton);
      await tester.tap(proceedButton);
      await tester.pumpAndSettle();

      // 4. Fill out Pickup Form and pick future date/time.
      await tester.enterText(
        find.byKey(const Key('pickupNameField')),
        'Aarav Sharma',
      );
      await tester.enterText(
        find.byKey(const Key('pickupPhoneField')),
        '9829012345',
      );

      final dateTimeButton = find.byKey(const Key('pickupDateTimeButton'));
      await tester.ensureVisible(dateTimeButton);
      await tester.tap(dateTimeButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      final submitPickupButton = find.byKey(const Key('submitPickupFormButton'));
      await tester.ensureVisible(submitPickupButton);
      await tester.tap(submitPickupButton);
      await tester.pumpAndSettle();

      // 5. Verify reservation appears in My Requests.
      expect(find.text('My Requests'), findsWidgets);
      expect(find.textContaining('Aarav Sharma'), findsAtLeastNWidgets(1));
      expect(find.textContaining('Request #JPR-'), findsAtLeastNWidgets(1));
    },
  );
}
