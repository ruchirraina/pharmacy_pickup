import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacy_pickup/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'end-to-end pickup flow: sign in -> add product -> cart -> submit pickup -> appears in My Requests',
    (tester) async {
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

      // 3. Navigate to Cart tab and proceed to Pickup Form.
      await tester.tap(find.text('Cart'));
      await tester.pumpAndSettle();
      expect(find.text('Paracetamol 500 mg Tablets'), findsOneWidget);

      await tester.tap(find.byKey(const Key('proceedToPickupButton')));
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

      await tester.tap(find.byKey(const Key('pickupDateTimeButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('submitPickupFormButton')));
      await tester.pumpAndSettle();

      // 5. Verify reservation appears in My Requests.
      expect(find.text('My Requests'), findsWidgets);
      expect(find.textContaining('Aarav Sharma'), findsOneWidget);
      expect(find.textContaining('JPR-'), findsOneWidget);
    },
  );
}
