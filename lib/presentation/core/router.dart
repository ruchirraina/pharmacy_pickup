import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/view_models/auth_view_model.dart';
import '../features/auth/views/sign_in_screen.dart';
import '../features/cart/views/cart_screen.dart';
import '../features/catalogue/views/catalogue_screen.dart';
import '../features/my_requests/views/my_requests_screen.dart';
import '../features/pickup_form/views/pickup_form_screen.dart';
import '../features/product_details/views/product_details_screen.dart';
import '../features/search/views/search_screen.dart';
import 'widgets/scaffold_with_nav_bar.dart';
import 'widgets/state_views.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void trigger() => notifyListeners();
}

/// Provides the declarative [GoRouter] wired to authentication state.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<AuthState>(
    authViewModelProvider,
    (_, _) => refreshNotifier.trigger(),
  );
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/catalogue',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authViewModelProvider);
      final location = state.matchedLocation;

      if (authState.isInitializing) {
        return location == '/splash' ? null : '/splash';
      }

      if (!authState.isAuthenticated) {
        return location == '/sign-in' ? null : '/sign-in';
      }

      if (location == '/sign-in' || location == '/splash') {
        return '/catalogue';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const Scaffold(
          body: LoadingStateView(),
        ),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) => ProductDetailsScreen(
          productId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/pickup-form',
        builder: (context, state) => const PickupFormScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/catalogue',
                builder: (context, state) => const CatalogueScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                builder: (context, state) => const CartScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/requests',
                builder: (context, state) => const MyRequestsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
