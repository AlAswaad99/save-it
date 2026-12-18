import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/auth/data/public_settings.dart';
import 'package:save_it/features/basket/data/basket_checkout.dart';
import 'package:save_it/features/basket/data/basket_store.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/basket/domain/basket_checkout.dart';
import 'package:save_it/features/basket/presentation/basket_screen.dart';
import 'package:save_it/features/orders/application/reservation_state.dart';
import 'package:save_it/features/orders/data/supabase_customer_status_repository.dart';
import 'package:save_it/features/orders/domain/customer_status_repository.dart';
import 'package:save_it/features/orders/domain/reservation.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/basket_store_fakes.dart';
import '../fakes/customer_status_fakes.dart';
import '../fakes/public_settings_fakes.dart';

void main() {
  testWidgets('the total is the sum of the lines in AED', (tester) async {
    await _pump(
      tester,
      basket: const Basket(
        restaurantId: 'olive',
        restaurantName: 'Olive Grove Bakery',
        lines: [
          BasketLine(
            listingId: 'croissant',
            qty: 2,
            name: 'Croissant box',
            price: '15.00',
          ),
          BasketLine(
            listingId: 'loaf',
            qty: 1,
            name: 'Sourdough loaf',
            price: '12.50',
          ),
        ],
      ),
      checkout: const BasketCheckout(
        address: 'Shams Boutik',
        pricesIncludeVat: true,
        maxActiveOrders: 2,
        activeOrders: 0,
        maxUnits: 2,
        availableByListing: {'croissant': 4, 'loaf': 3},
        signedIn: true,
      ),
    );

    expect(find.text('AED 42.50'), findsOneWidget);
    expect(find.text('incl. VAT'), findsOneWidget);
    expect(
      find.text(
        "Pay at the counter when you collect. There's no payment in the app.",
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('basket-total')), findsOneWidget);
  });

  testWidgets('the active-order limit replaces Reserve', (tester) async {
    await _pump(
      tester,
      basket: const Basket(
        restaurantId: 'olive',
        restaurantName: 'Olive Grove Bakery',
        lines: [
          BasketLine(
            listingId: 'croissant',
            qty: 2,
            name: 'Croissant box',
            price: '15.00',
          ),
        ],
      ),
      checkout: const BasketCheckout(
        pricesIncludeVat: true,
        maxActiveOrders: 2,
        activeOrders: 2,
        maxUnits: 2,
        availableByListing: {'croissant': 4},
        signedIn: true,
      ),
    );

    expect(find.text('AED 30'), findsWidgets);
    expect(
      find.text(
        'You have 2 active orders. Collect one before reserving again.',
      ),
      findsOneWidget,
    );
    final reserve = tester.widget<SaveItButton>(
      find.widgetWithText(SaveItButton, 'Reserve'),
    );
    expect(reserve.onPressed, isNull);
    expect(find.text('View my orders'), findsOneWidget);
  });

  testWidgets('a guest who taps Reserve is asked to sign in', (tester) async {
    await _pump(
      tester,
      basket: const Basket(
        restaurantId: 'olive',
        restaurantName: 'Olive Grove Bakery',
        lines: [
          BasketLine(
            listingId: 'croissant',
            qty: 1,
            name: 'Croissant box',
            price: '15.00',
          ),
        ],
      ),
      checkout: const BasketCheckout(
        pricesIncludeVat: true,
        maxActiveOrders: 2,
        activeOrders: 0,
        maxUnits: 2,
        availableByListing: {'croissant': 4},
        signedIn: false,
      ),
    );

    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();
    expect(find.text('Log in or sign up to reserve.'), findsOneWidget);
  });

  testWidgets(
    'SI005 highlights the item and sets the stepper to the stock left',
    (tester) async {
      await _pump(
        tester,
        basket: const Basket(
          restaurantId: 'olive',
          restaurantName: 'Olive Grove Bakery',
          lines: [
            BasketLine(
              listingId: 'croissant',
              qty: 2,
              name: 'Croissant box',
              price: '15.00',
            ),
          ],
        ),
        checkout: const BasketCheckout(
          pricesIncludeVat: true,
          maxActiveOrders: 2,
          activeOrders: 0,
          maxUnits: 2,
          availableByListing: {'croissant': 4},
          signedIn: true,
        ),
        issue: const StockIssue(listingId: 'croissant', available: 1),
      );

      expect(find.byKey(const Key('stock-changed')), findsOneWidget);
      expect(find.textContaining('only 1 left'), findsWidgets);
      expect(find.byKey(const Key('stock-issue-croissant')), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      final plus = tester.widget<IconButton>(
        find.byKey(const Key('plus-croissant')),
      );
      expect(plus.onPressed, isNull);

      await tester.tap(find.text('Update basket'));
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);
      expect(find.byKey(const Key('stock-issue-croissant')), findsNothing);
      expect(find.text('Reserve'), findsOneWidget);
    },
  );

  testWidgets('a suspended customer sees the pause instead of Reserve', (
    tester,
  ) async {
    final store = MemoryBasketStore()
      ..basket = const Basket(
        restaurantId: 'olive',
        restaurantName: 'Olive Grove Bakery',
        lines: [
          BasketLine(
            listingId: 'croissant',
            qty: 1,
            name: 'Croissant box',
            price: '15.00',
          ),
        ],
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSessionProvider.overrideWith(_CustomerSession.new),
          customerStatusRepositoryProvider.overrideWithValue(
            const FixedCustomerStatusRepository(
              CustomerStatus(
                status: 'suspended',
                noshowCount: 3,
                warnAt: 2,
                suspendAt: 3,
              ),
            ),
          ),
          publicSettingsProvider.overrideWithValue(
            const FixedPublicSettings('contact@arisehub.org'),
          ),
          basketStoreProvider.overrideWithValue(store),
          basketCheckoutSourceProvider.overrideWithValue(
            const _FixedCheckout(
              BasketCheckout(
                address: 'Shams Boutik',
                pricesIncludeVat: true,
                maxActiveOrders: 2,
                activeOrders: 0,
                maxUnits: 2,
                availableByListing: {'croissant': 4},
                signedIn: true,
              ),
            ),
          ),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            initialLocation: '/basket',
            routes: [
              GoRoute(
                path: '/basket',
                builder: (context, state) => const BasketScreen(),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reservations-paused')), findsOneWidget);
    expect(find.textContaining('contact@arisehub.org'), findsOneWidget);
    expect(find.text('Reserve'), findsNothing);
  });
}

class _CustomerSession extends AppSessionController {
  @override
  AppSession build() => const AppSession.customer(profileComplete: true);
}

Future<void> _pump(
  WidgetTester tester, {
  required Basket basket,
  required BasketCheckout checkout,
  StockIssue? issue,
}) {
  final store = MemoryBasketStore()..basket = basket;
  return tester
      .pumpWidget(
        ProviderScope(
          overrides: [
            basketStoreProvider.overrideWithValue(store),
            basketCheckoutSourceProvider.overrideWithValue(
              _FixedCheckout(checkout),
            ),
            if (issue != null)
              stockIssueProvider.overrideWith(() => _SeededIssue(issue)),
          ],
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              initialLocation: '/basket',
              routes: [
                GoRoute(
                  path: '/basket',
                  builder: (context, state) => const BasketScreen(),
                ),
                GoRoute(
                  path: '/orders',
                  builder: (context, state) => const SizedBox(),
                ),
                GoRoute(
                  path: '/checkout',
                  builder: (context, state) => const SizedBox(),
                ),
                GoRoute(
                  path: '/auth/email',
                  builder: (context, state) => const SizedBox(),
                ),
              ],
            ),
          ),
        ),
      )
      .then((_) => tester.pumpAndSettle());
}

class _FixedCheckout implements BasketCheckoutSource {
  const _FixedCheckout(this.checkout);

  final BasketCheckout checkout;

  @override
  Future<BasketCheckout> load(Basket basket) async => checkout;
}

class _SeededIssue extends StockIssueController {
  _SeededIssue(this.issue);

  final StockIssue issue;

  @override
  StockIssue? build() => issue;
}
