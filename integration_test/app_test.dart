import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacy_pickup/app.dart';
import 'package:pharmacy_pickup/data/services/local_database_service.dart';

Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      await tester.pumpAndSettle();
      return;
    }
  }
  await tester.pumpAndSettle();
}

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
      await _pumpUntilFound(tester, find.byKey(const Key('signInEmailField')));
      await tester.enterText(
        find.byKey(const Key('signInEmailField')),
        'asha@jaipur.in',
      );
      await tester.enterText(
        find.byKey(const Key('signInPasswordField')),
        'jaipur123',
      );
      final signInButton = find.byKey(const Key('signInSubmitButton'));
      await tester.ensureVisible(signInButton);
      await tester.tap(signInButton);
      await tester.pumpAndSettle();
      await _pumpUntilFound(tester, find.byKey(const Key('productCard-otc-001')));

      // 2. Add Paracetamol from Catalogue.
      expect(find.byKey(const Key('productCard-otc-001')), findsOneWidget);
      await tester.tap(find.byKey(const Key('quickAdd-otc-001')));
      await tester.pumpAndSettle();

      // 3. Navigate to Cart tab, dismiss any snackbar, and proceed to Pickup Form.
      await tester.tap(find.text('Cart'));
      await tester.pumpAndSettle();
      await _pumpUntilFound(tester, find.text('Paracetamol 500 mg Tablets'));
      expect(find.text('Paracetamol 500 mg Tablets'), findsOneWidget);

      final proceedButton = find.byKey(const Key('proceedToPickupButton'));
      ScaffoldMessenger.of(tester.element(proceedButton)).hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.ensureVisible(proceedButton);
      await tester.tap(proceedButton);
      await tester.pumpAndSettle();
      await _pumpUntilFound(tester, find.byKey(const Key('pickupNameField')));

      // 4. Fill out Pickup Form and pick future date/time.
      await tester.enterText(
        find.byKey(const Key('pickupNameField')),
        'Aarav Sharma',
      );
      await tester.enterText(
        find.byKey(const Key('pickupPhoneField')),
        '9829012345',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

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

      // 5. Wait for navigation to My Requests (tap tab if still in shell).
      final myRequestsScreen = find.byKey(const Key('myRequestsScreen'));
      await _pumpUntilFound(tester, myRequestsScreen);
      if (myRequestsScreen.evaluate().isEmpty) {
        final requestsTab = find.byKey(const Key('navTabRequests'));
        if (requestsTab.evaluate().isNotEmpty) {
          await tester.tap(requestsTab);
          await tester.pumpAndSettle();
        }
      }

      // 6. Verify My Requests screen and the newly submitted reservation.
      expect(myRequestsScreen, findsOneWidget);
      expect(find.byKey(const Key('myRequestsTitle')), findsOneWidget);
      expect(find.text('My Requests'), findsWidgets);
      await _pumpUntilFound(tester, find.textContaining('Aarav Sharma'));
      expect(find.textContaining('Aarav Sharma'), findsAtLeastNWidgets(1));
      expect(find.textContaining('Request #JPR-'), findsAtLeastNWidgets(1));
    },
  );
}
