import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/basket/data/basket_checkout.dart';
import 'package:save_it/features/basket/data/basket_store.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/basket/domain/basket_checkout.dart';
import 'package:save_it/features/basket/presentation/basket_screen.dart';
import 'package:save_it/features/orders/data/notification_prompt.dart';
import 'package:save_it/features/orders/data/pass_cache.dart';
import 'package:save_it/features/orders/data/reserve_gateway.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/features/orders/domain/reservation.dart';
import 'package:save_it/features/orders/presentation/checkout_screen.dart';
import 'package:save_it/features/orders/presentation/order_detail_screen.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/basket_store_fakes.dart';
import '../fakes/notification_prompt_fakes.dart';

void main() {
  testWidgets('confirm shows the basket and a stock error returns to it', (
    tester,
  ) async {
    final store = MemoryBasketStore()
      ..basket = const Basket(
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
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          basketStoreProvider.overrideWithValue(store),
          basketCheckoutSourceProvider.overrideWithValue(
            const _FixedCheckout(
              BasketCheckout(
                address: 'Shams Boutik',
                windowStart: null,
                windowEnd: null,
                pricesIncludeVat: true,
                maxActiveOrders: 2,
                activeOrders: 0,
                maxUnits: 2,
                availableByListing: {'croissant': 4},
                signedIn: true,
              ),
            ),
          ),
          reserveGatewayProvider.overrideWithValue(_OutOfStock()),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            initialLocation: '/checkout',
            routes: [
              GoRoute(
                path: '/checkout',
                builder: (context, state) => const CheckoutScreen(),
              ),
              GoRoute(
                path: '/basket',
                builder: (context, state) => const BasketScreen(),
              ),
              GoRoute(
                path: '/orders/:id',
                builder: (context, state) =>
                    const SizedBox(key: Key('order-detail')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Confirm reservation'), findsWidgets);
    expect(find.text('Croissant box × 2'), findsOneWidget);
    expect(find.textContaining('no-shows'), findsOneWidget);

    final confirm = find.widgetWithText(SaveItButton, 'Confirm reservation');
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('stock-changed')), findsOneWidget);
    expect(find.byKey(const Key('stock-issue-croissant')), findsOneWidget);
  });

  testWidgets('Allow stores the notification token once', (tester) async {
    final prompts = MemoryNotificationPrompt();
    final push = _Push();
    final tokens = MemoryDeviceTokenStore();
    await _pumpCheckout(
      tester,
      prompts: prompts,
      push: push,
      tokens: tokens,
      userId: 'user-1',
    );

    await tester.ensureVisible(
      find.widgetWithText(SaveItButton, 'Confirm reservation'),
    );
    await tester.tap(find.widgetWithText(SaveItButton, 'Confirm reservation'));
    await tester.pumpAndSettle();

    expect(find.text('Reservation confirmed'), findsOneWidget);
    await tester.tap(find.widgetWithText(SaveItButton, 'Allow'));
    await tester.pumpAndSettle();

    expect(push.asked, isTrue);
    expect(tokens.userId, 'user-1');
    expect(tokens.token, 'fcm-1');
    expect(tokens.platform, 'android');
    expect(prompts.seen, isTrue);
    expect(find.byKey(const Key('order-detail')), findsOneWidget);
  });

  testWidgets('Not now does not ask for a token', (tester) async {
    final prompts = MemoryNotificationPrompt();
    final push = _Push();
    final tokens = MemoryDeviceTokenStore();
    await _pumpCheckout(
      tester,
      prompts: prompts,
      push: push,
      tokens: tokens,
      userId: 'user-1',
    );

    await tester.ensureVisible(
      find.widgetWithText(SaveItButton, 'Confirm reservation'),
    );
    await tester.tap(find.widgetWithText(SaveItButton, 'Confirm reservation'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SaveItButton, 'Not now'));
    await tester.pumpAndSettle();

    expect(push.asked, isFalse);
    expect(tokens.token, isNull);
    expect(prompts.seen, isTrue);
  });

  testWidgets('confirming a reservation opens the pickup pass', (tester) async {
    final prompts = MemoryNotificationPrompt();
    final push = _Push();
    final tokens = MemoryDeviceTokenStore();
    await _pumpCheckout(
      tester,
      prompts: prompts,
      push: push,
      tokens: tokens,
      userId: 'user-1',
      showPass: true,
    );

    await tester.ensureVisible(
      find.widgetWithText(SaveItButton, 'Confirm reservation'),
    );
    await tester.tap(find.widgetWithText(SaveItButton, 'Confirm reservation'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SaveItButton, 'Not now'));
    await tester.pumpAndSettle();

    expect(find.text('K 7 Q 2 M X'), findsOneWidget);
    expect(find.text('Pickup pass'), findsOneWidget);
    final qr = tester.widget<PickupQrCode>(find.byType(PickupQrCode));
    expect(qr.payload, 'saveit:v1:${'a' * 32}');
  });
}

Future<void> _pumpCheckout(
  WidgetTester tester, {
  required MemoryNotificationPrompt prompts,
  required _Push push,
  required MemoryDeviceTokenStore tokens,
  required String userId,
  bool showPass = false,
}) async {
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
        basketStoreProvider.overrideWithValue(store),
        passCacheProvider.overrideWithValue(_UnavailablePassCache()),
        notificationPromptStoreProvider.overrideWithValue(prompts),
        pushClientProvider.overrideWithValue(push),
        deviceTokenStoreProvider.overrideWithValue(tokens),
        accountIdProvider.overrideWithValue(FixedAccountId(userId)),
        basketCheckoutSourceProvider.overrideWithValue(
          const _FixedCheckout(
            BasketCheckout(
              address: 'Shams Boutik',
              windowStart: null,
              windowEnd: null,
              pricesIncludeVat: true,
              maxActiveOrders: 2,
              activeOrders: 0,
              maxUnits: 2,
              availableByListing: {'croissant': 4},
              signedIn: true,
            ),
          ),
        ),
        reserveGatewayProvider.overrideWithValue(_Reserved()),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: '/checkout',
          routes: [
            GoRoute(
              path: '/checkout',
              builder: (context, state) => const CheckoutScreen(),
            ),
            GoRoute(
              path: '/orders/:id',
              builder: (context, state) => showPass
                  ? OrderDetailScreen(orderId: state.pathParameters['id'] ?? '')
                  : const SizedBox(key: Key('order-detail')),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Push implements PushClient {
  var asked = false;

  @override
  Future<bool> requestPermission() async {
    asked = true;
    return true;
  }

  @override
  Future<String?> token() async => 'fcm-1';
}

class _Reserved implements ReserveGateway {
  @override
  Future<Reservation> reserve({
    required String restaurantId,
    required List<BasketLine> lines,
  }) async {
    return Reservation(
      orderId: 'order-1',
      code: 'K7Q2MX',
      pickupToken: 'a' * 32,
      total: 15,
      windowStart: DateTime.utc(2026, 11, 23, 12),
      windowEnd: DateTime.utc(2026, 11, 23, 17),
    );
  }
}

class _FixedCheckout implements BasketCheckoutSource {
  const _FixedCheckout(this.checkout);

  final BasketCheckout checkout;

  @override
  Future<BasketCheckout> load(Basket basket) async => checkout;
}

class _OutOfStock implements ReserveGateway {
  @override
  Future<Reservation> reserve({
    required String restaurantId,
    required List<BasketLine> lines,
  }) async {
    throw const AppException(
      'SI005',
      detail: '{"listing_id":"croissant","available":1}',
    );
  }
}

class _UnavailablePassCache extends MemoryPassCache {
  @override
  Future<void> write(List<PickupPass> passes) async =>
      throw StateError('disk full');
}
