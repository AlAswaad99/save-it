import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/config/env.dart';
import 'package:save_it/core/dev/widget_gallery_screen.dart';
import 'package:save_it/core/log/file_log.dart';
import 'package:save_it/core/router/app_redirect.dart';
import 'package:save_it/core/router/app_shell.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/features/auth/presentation/code_screen.dart';
import 'package:save_it/features/auth/presentation/complete_profile_screen.dart';
import 'package:save_it/features/auth/presentation/email_screen.dart';
import 'package:save_it/features/basket/presentation/basket_screen.dart';
import 'package:save_it/features/business/account/presentation/business_login_screen.dart';
import 'package:save_it/features/business/account/presentation/restaurant_account_screen.dart';
import 'package:save_it/features/business/account/presentation/restaurant_terms_screen.dart';
import 'package:save_it/features/business/listings/presentation/listing_form_screen.dart';
import 'package:save_it/features/business/listings/presentation/listings_screen.dart';
import 'package:save_it/features/business/listings/presentation/repeat_yesterday_screen.dart';
import 'package:save_it/features/business/orders/presentation/business_order_detail_screen.dart';
import 'package:save_it/features/business/orders/presentation/business_orders_screen.dart';
import 'package:save_it/features/business/pickup_window/presentation/pickup_window_screen.dart';
import 'package:save_it/features/business/reports/presentation/reports_screen.dart';
import 'package:save_it/features/business/scan/presentation/enter_code_screen.dart';
import 'package:save_it/features/business/scan/presentation/pickup_result_screen.dart';
import 'package:save_it/features/business/scan/presentation/scan_screen.dart';
import 'package:save_it/features/business/shared/presentation/business_chrome.dart';
import 'package:save_it/features/business/today/presentation/today_screen.dart';
import 'package:save_it/features/discovery/presentation/explore_screen.dart';
import 'package:save_it/features/location/presentation/area_screen.dart';
import 'package:save_it/features/onboarding/application/walkthrough_controller.dart';
import 'package:save_it/features/onboarding/presentation/splash_screen.dart';
import 'package:save_it/features/onboarding/presentation/welcome_screen.dart';
import 'package:save_it/features/orders/presentation/checkout_screen.dart';
import 'package:save_it/features/orders/presentation/order_detail_screen.dart';
import 'package:save_it/features/orders/presentation/orders_screen.dart';
import 'package:save_it/features/profile/presentation/edit_profile_screen.dart';
import 'package:save_it/features/profile/presentation/legal_screen.dart';
import 'package:save_it/features/profile/presentation/profile_screen.dart';
import 'package:save_it/features/restaurant/presentation/restaurant_screen.dart';
import 'package:save_it/l10n/app_localizations.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final isDev = ref.watch(envProvider).isDev;
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(appSessionProvider, (_, _) {
      refresh.value++;
    })
    ..listen(walkthroughSeenProvider, (_, _) {
      refresh.value++;
    })
    ..onDispose(refresh.dispose);
  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    observers: [FileLogRouteObserver()],
    redirect: (_, state) {
      final seen = ref.read(walkthroughSeenProvider);
      final session = ref.read(appSessionProvider);
      if (!seen.hasValue) {
        FileLog.record(
          'redirect wait walkthrough ${describeGoRouterState(state)} '
          'session=$session',
        );
        return null;
      }
      final target = resolveAppRedirect(
        state.uri,
        session,
        walkthroughSeen: seen.requireValue,
      );
      FileLog.record(
        'redirect ${target ?? 'stay'} ${describeGoRouterState(state)} '
        'walkthrough=${seen.requireValue} session=$session',
      );
      return target;
    },
    routes: buildAppRoutes(isDev: isDev),
  );
  void logCurrentRoute() {
    logRouteMatchList('now', router.routerDelegate.currentConfiguration);
  }

  router.routerDelegate.addListener(logCurrentRoute);
  ref.onDispose(() => router.routerDelegate.removeListener(logCurrentRoute));
  ref.onDispose(router.dispose);
  return router;
});

List<RouteBase> buildAppRoutes({required bool isDev}) {
  return [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeScreen(),
    ),
    GoRoute(path: '/area', builder: (context, state) => const AreaScreen()),
    GoRoute(
      path: '/auth/email',
      builder: (context, state) => EmailScreen(
        returnTo: state.uri.queryParameters['from'] ?? '/explore',
      ),
    ),
    GoRoute(
      path: '/auth/code',
      builder: (context, state) => CodeScreen(
        email: state.uri.queryParameters['email'] ?? '',
        returnTo: state.uri.queryParameters['from'] ?? '/explore',
      ),
    ),
    GoRoute(
      path: '/auth/profile',
      builder: (context, state) => const CompleteProfileScreen(),
    ),
    GoRoute(
      path: '/legal/terms',
      builder: (context, state) => LegalScreen(
        title: _l10n(context).termsLink,
        document: _l10n(context).termsDocument,
      ),
    ),
    GoRoute(
      path: '/legal/privacy',
      builder: (context, state) => LegalScreen(
        title: _l10n(context).privacyLink,
        document: _l10n(context).privacyDocument,
      ),
    ),
    GoRoute(path: '/basket', builder: (context, state) => const BasketScreen()),
    GoRoute(
      path: '/checkout',
      builder: (context, state) => const CheckoutScreen(),
    ),
    GoRoute(
      path: '/restaurant/:id',
      builder: (context, state) =>
          RestaurantScreen(restaurantId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/orders/:id',
      builder: (context, state) =>
          OrderDetailScreen(orderId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/profile/edit',
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/business/login',
      builder: (context, state) => const BusinessLoginScreen(),
    ),
    GoRoute(
      path: '/business/terms',
      builder: (context, state) => const RestaurantTermsScreen(),
    ),
    GoRoute(
      path: '/business/pickup-window',
      builder: (context, state) => const PickupWindowScreen(),
    ),
    GoRoute(
      path: '/business/listings/new',
      builder: (context, state) => const ListingFormScreen(),
    ),
    GoRoute(
      path: '/business/listings/repeat',
      builder: (context, state) => const RepeatYesterdayScreen(),
    ),
    GoRoute(
      path: '/business/listings/:id',
      builder: (context, state) =>
          ListingFormScreen(listingId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/business/orders/:id',
      builder: (context, state) =>
          BusinessOrderDetailScreen(orderId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/business/scan/code',
      builder: (context, state) => const EnterCodeScreen(),
    ),
    GoRoute(
      path: '/business/scan/result',
      builder: (context, state) => const PickupResultScreen(),
    ),
    GoRoute(
      path: '/business/account',
      builder: (context, state) => const RestaurantAccountScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return BusinessShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/business/today',
              builder: (context, state) => const TodayScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/business/listings',
              builder: (context, state) => const ListingsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/business/scan',
              builder: (context, state) => const ScanScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/business/orders',
              builder: (context, state) => const BusinessOrdersScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/business/reports',
              builder: (context, state) => const ReportsScreen(),
            ),
          ],
        ),
      ],
    ),
    if (isDev)
      GoRoute(
        path: '/dev/gallery',
        builder: (context, state) => const WidgetGalleryScreen(),
      ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/explore',
              builder: (context, state) => const ExploreScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/orders',
              builder: (context, state) => const OrdersScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ];
}

AppLocalizations _l10n(BuildContext context) {
  final localizations = AppLocalizations.of(context);
  if (localizations == null) {
    throw StateError('AppLocalizations is not installed');
  }
  return localizations;
}
