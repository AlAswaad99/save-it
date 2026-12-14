import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/features/business/data/business_home.dart';
import 'package:save_it/features/business/data/restaurant_orders.dart';
import 'package:save_it/features/business/domain/restaurant_order.dart';
import 'package:save_it/features/business/domain/today_summary.dart';
import 'package:save_it/features/business/presentation/business_order_detail_screen.dart';
import 'package:save_it/features/business/presentation/business_orders_screen.dart';
import 'package:save_it/features/business/presentation/enter_code_screen.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/l10n/app_localizations.dart';

void main() {
  testWidgets('newest stays first and the status filter narrows the list', (
    tester,
  ) async {
    final orders = MemoryRestaurantOrders([_sara, _lina]);
    await _pump(tester, orders: orders);

    expect(
      tester.getTopLeft(find.text('Sara')).dy,
      lessThan(tester.getTopLeft(find.text('Lina')).dy),
    );
    expect(find.text('Croissant box × 2'), findsOneWidget);
    expect(find.text('AED 30'), findsOneWidget);

    await tester.tap(find.byKey(const Key('order-filter-reserved')));
    await tester.pumpAndSettle();
    expect(orders.calls, contains('reserved'));
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('Lina'), findsNothing);

    await tester.tap(find.byKey(const Key('order-filter-collected')));
    await tester.pumpAndSettle();
    expect(find.text('Lina'), findsOneWidget);
    expect(find.text('Sara'), findsNothing);

    await tester.tap(find.byKey(const Key('order-filter-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('restaurant-order-newer')));
    await tester.pumpAndSettle();
    expect(find.text('N E W E R 2'), findsOneWidget);
    expect(find.text('Today, 19:12'), findsOneWidget);
    expect(find.text('20:00 to 21:30'), findsOneWidget);
    expect(find.text('Mark as collected (enter code)'), findsOneWidget);
  });

  testWidgets('an empty day explains that no orders have come in', (
    tester,
  ) async {
    await _pump(tester, orders: MemoryRestaurantOrders(const []));
    expect(find.text('No orders today'), findsOneWidget);
    expect(
      find.text(
        "New orders appear here, and you'll get a notification for each one.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('a failed load can be retried', (tester) async {
    await _pump(tester, orders: const BrokenRestaurantOrders());
    expect(find.text("We couldn't load today's orders."), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}

final _sara = RestaurantOrder(
  id: 'newer',
  code: 'NEWER2',
  status: 'reserved',
  customerName: 'Sara',
  reservedAt: DateTime.utc(2026, 11, 23, 15, 12),
  windowStart: DateTime.utc(2026, 11, 23, 16),
  windowEnd: DateTime.utc(2026, 11, 23, 17, 30),
  total: 30,
  items: const [PassItem(name: 'Croissant box', quantity: 2, lineTotal: 30)],
);

final _lina = RestaurantOrder(
  id: 'older',
  code: 'OLDER2',
  status: 'collected',
  customerName: 'Lina',
  reservedAt: DateTime.utc(2026, 11, 23, 13, 55),
  windowStart: DateTime.utc(2026, 11, 23, 16),
  windowEnd: DateTime.utc(2026, 11, 23, 17, 30),
  total: 20,
  items: const [PassItem(name: 'Cinnamon rolls', quantity: 2, lineTotal: 20)],
);

final _home = BusinessHome(
  restaurantName: 'Olive Grove Bakery',
  summary: TodaySummary(
    status: 'active',
    supportEmail: 'contact@arisehub.org',
    date: DateTime.utc(2026, 11, 23),
    windowStart: DateTime.utc(2026, 11, 23, 16),
    windowEnd: DateTime.utc(2026, 11, 23, 17, 30),
    liveListings: 1,
    itemsLeft: 2,
    reserved: 1,
    collected: 0,
  ),
);

class MemoryRestaurantOrders implements RestaurantOrdersRepository {
  MemoryRestaurantOrders(this.rows);

  final List<RestaurantOrder> rows;
  final calls = <String?>[];

  @override
  Future<List<RestaurantOrder>> load(String? status) async {
    calls.add(status);
    return [
      for (final order in rows)
        if (status == null || order.status == status) order,
    ];
  }
}

class BrokenRestaurantOrders implements RestaurantOrdersRepository {
  const BrokenRestaurantOrders();

  @override
  Future<List<RestaurantOrder>> load(String? status) async {
    throw StateError('down');
  }
}

Future<void> _pump(
  WidgetTester tester, {
  required RestaurantOrdersRepository orders,
}) async {
  final router = GoRouter(
    initialLocation: '/business/orders',
    routes: [
      GoRoute(
        path: '/business/orders',
        builder: (context, state) => const BusinessOrdersScreen(),
      ),
      GoRoute(
        path: '/business/orders/:id',
        builder: (context, state) => BusinessOrderDetailScreen(
          orderId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/business/scan/code',
        builder: (context, state) => const EnterCodeScreen(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        restaurantOrdersRepositoryProvider.overrideWithValue(orders),
        businessHomeProvider.overrideWith((ref) async => _home),
        connectivitySourceProvider.overrideWithValue(
          const FixedConnectivity(true),
        ),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
