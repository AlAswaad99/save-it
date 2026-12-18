import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/orders/application/orders_controller.dart';
import 'package:save_it/features/orders/data/supabase_orders_repository.dart';
import 'package:save_it/features/orders/data/pass_cache.dart';
import 'package:save_it/features/orders/domain/customer_order.dart';
import 'package:save_it/features/orders/domain/orders_repository.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/features/orders/presentation/order_detail_screen.dart';
import 'package:save_it/features/orders/presentation/orders_screen.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/connectivity_fakes.dart';
import '../fakes/orders_repository_fakes.dart';

void main() {
  testWidgets('past orders append the next page without repeating the cursor', (
    tester,
  ) async {
    final repository = MemoryOrdersRepository()
      ..past = List.generate(26, (i) => _order(id: '$i', status: 'collected'));
    final container = ProviderContainer(
      overrides: [
        passCacheProvider.overrideWithValue(MemoryPassCache()),
        appSessionProvider.overrideWith(_CustomerSession.new),
        ordersRepositoryProvider.overrideWithValue(repository),
        connectivitySourceProvider.overrideWithValue(
          const FixedConnectivity(true),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: OrdersScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    expect(container.read(pastOrdersProvider).requireValue.past, hasLength(25));
    await tester.scrollUntilVisible(find.text('Load more orders'), 400);
    repository.failNextPage = true;
    await tester.tap(find.text('Load more orders'));
    await tester.pumpAndSettle();
    final failed = container.read(pastOrdersProvider).requireValue;
    expect(failed.past, hasLength(25));
    expect(failed.pageFailed, isTrue);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(
      container
          .read(pastOrdersProvider)
          .requireValue
          .past
          .map((r) => r.id)
          .toSet(),
      hasLength(26),
    );
  });

  testWidgets('cancelled shows the reason and expired shows the no-show note', (
    tester,
  ) async {
    final repository = MemoryOrdersRepository()
      ..active = [_order(id: 'live', status: 'reserved')]
      ..past = [
        _order(id: 'gone', status: 'cancelled', cancelReason: 'sold_out'),
        _order(id: 'missed', status: 'expired'),
      ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSessionProvider.overrideWith(_CustomerSession.new),
          ordersRepositoryProvider.overrideWithValue(repository),
          passCacheProvider.overrideWithValue(
            MemoryPassCache()
              ..passes = [
                repository.active.first.toPass().copyWith(
                  pickupToken: 'a' * 32,
                ),
              ],
          ),
          connectivitySourceProvider.overrideWithValue(
            const FixedConnectivity(true),
          ),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 23, 12)),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            initialLocation: '/orders',
            routes: [
              GoRoute(
                path: '/orders',
                builder: (context, state) => const OrdersScreen(),
              ),
              GoRoute(
                path: '/orders/:id',
                builder: (context, state) => OrderDetailScreen(
                  orderId: state.pathParameters['id'] ?? '',
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Olive Grove Bakery'), findsOneWidget);
    expect(find.text('RESERVED'), findsOneWidget);
    expect(find.text('CANCELLED'), findsNothing);
    await tester.tap(find.byKey(const Key('order-card-live')));
    await tester.pumpAndSettle();
    expect(find.byType(PickupQrCode), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    expect(find.text('CANCELLED'), findsOneWidget);
    expect(find.text('EXPIRED'), findsOneWidget);

    await tester.tap(find.byKey(const Key('order-card-gone')));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled by restaurant: Sold out'), findsOneWidget);
    expect(find.text("There's nothing to pay."), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('order-card-missed')));
    await tester.pumpAndSettle();
    expect(
      find.text('Not collected in time; counts as a no-show'),
      findsOneWidget,
    );
    expect(find.text('The pickup window ended at 21:00.'), findsOneWidget);
  });

  testWidgets('one refresh moves a reserved order to collected', (
    tester,
  ) async {
    final repository = _ChangingOrders();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSessionProvider.overrideWith(_CustomerSession.new),
          ordersRepositoryProvider.overrideWithValue(repository),
          passCacheProvider.overrideWithValue(MemoryPassCache()),
          connectivitySourceProvider.overrideWithValue(
            const FixedConnectivity(true),
          ),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 23, 12)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: OrdersScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('RESERVED'), findsOneWidget);

    repository.showCollected = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('RESERVED'), findsNothing);
    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    expect(find.text('COLLECTED'), findsOneWidget);
  });
}

class _ChangingOrders implements OrdersRepository {
  var showCollected = false;

  @override
  Future<List<CustomerOrder>> load(
    String scope, {
    CustomerOrder? before,
    String? orderId,
  }) async {
    if (scope == 'active') {
      return showCollected
          ? const []
          : [_order(id: 'live', status: 'reserved')];
    }
    return showCollected ? [_order(id: 'live', status: 'collected')] : const [];
  }
}

class _CustomerSession extends AppSessionController {
  @override
  AppSession build() => const AppSession.customer(profileComplete: true);
}

CustomerOrder _order({
  required String id,
  required String status,
  String? cancelReason,
}) {
  return CustomerOrder(
    id: id,
    code: 'K7Q2MX',
    status: status,
    restaurantName: 'Olive Grove Bakery',
    address: 'Shams Boutik',
    windowStart: DateTime.utc(2026, 11, 23, 12),
    windowEnd: DateTime.utc(2026, 11, 23, 17),
    total: 15,
    items: const [PassItem(name: 'Croissant box', quantity: 1, lineTotal: 15)],
    cancelReason: cancelReason,
    reservedAt: DateTime.utc(2026, 11, 23, 11),
  );
}
