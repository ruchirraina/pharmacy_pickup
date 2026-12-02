import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacy_pickup/presentation/features/auth/views/sign_in_screen.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

void main() {
  group('SignInScreen Widget Tests', () {
    testWidgets('validates email and 6+ char password before signing in',
        (tester) async {
      final authRepo = FakeAuthRepository();
      await tester.pumpWidget(
        buildTestHarness(
          home: const SignInScreen(),
          authRepo: authRepo,
        ),
      );
      await tester.pumpAndSettle();

      // Submit empty form -> validation errors appear.
      final submitFinder = find.byKey(const Key('signInSubmitButton'));
      await tester.ensureVisible(submitFinder);
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();

      expect(find.text('Please enter a valid email address'), findsOneWidget);
      expect(
        find.text('Password must be at least 6 characters'),
        findsOneWidget,
      );
      expect(authRepo.signInCallCount, 0);

      // Enter valid email + 6+ char password -> signIn is called.
      await tester.enterText(
        find.byKey(const Key('signInEmailField')),
        'asha@jaipur.in',
      );
      await tester.enterText(
        find.byKey(const Key('signInPasswordField')),
        'jaipur123',
      );
      await tester.ensureVisible(submitFinder);
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();

      expect(authRepo.signInCallCount, 1);
    });

    testWidgets('switches language from English to Hindi', (tester) async {
      await tester.pumpWidget(
        buildTestHarness(home: const SignInScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);

      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();

      expect(find.text('स्वागत है'), findsOneWidget);
      expect(find.text('हिं'), findsOneWidget);
    });
  });
}
