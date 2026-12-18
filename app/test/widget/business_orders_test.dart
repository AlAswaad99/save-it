import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/features/business/orders/data/cancel_order.dart';
import 'package:save_it/features/business/orders/data/supabase_restaurant_orders_repository.dart';
import 'package:save_it/features/business/orders/domain/restaurant_order.dart';
import 'package:save_it/features/business/orders/domain/restaurant_orders_repository.dart';
import 'package:save_it/features/business/orders/presentation/business_order_detail_screen.dart';
import 'package:save_it/features/business/orders/presentation/business_orders_screen.dart';
import 'package:save_it/features/business/scan/presentation/enter_code_screen.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';
import 'package:save_it/features/business/today/domain/today_summary.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/connectivity_fakes.dart';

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

  testWidgets('sold out cancels and other needs a note', (tester) async {
    final gateway = RecordingCancel();
    await _pump(
      tester,
      orders: MemoryRestaurantOrders([_sara]),
      cancel: gateway,
    );
    await tester.tap(find.byKey(const Key('restaurant-order-newer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cancel-order')));
    await tester.pumpAndSettle();

    expect(find.text("Cancel Sara's order?"), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Cancel order'),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const Key('cancel-reason-sold_out')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cancel-order-confirm')));
    await tester.pumpAndSettle();

    expect(gateway.orderId, 'newer');
    expect(gateway.reason, 'sold_out');
    expect(gateway.note, isNull);
    expect(find.text("Cancel Sara's order?"), findsNothing);
  });

  testWidgets('other stays closed until a note is entered', (tester) async {
    final gateway = RecordingCancel();
    await _pump(
      tester,
      orders: MemoryRestaurantOrders([_sara]),
      cancel: gateway,
    );
    await tester.tap(find.byKey(const Key('restaurant-order-newer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cancel-order')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cancel-reason-other')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Cancel order'),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(
      find.byKey(const Key('cancel-note')),
      'Short of stock',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('cancel-order-confirm')));
    await tester.pumpAndSettle();

    expect(gateway.reason, 'other');
    expect(gateway.note, 'Short of stock');
  });

  testWidgets(
    'keep order does not cancel, and a status error stays on the sheet',
    (tester) async {
      final gateway = RecordingCancel()..error = const AppException('SI041');
      await _pump(
        tester,
        orders: MemoryRestaurantOrders([_sara]),
        cancel: gateway,
      );
      await tester.tap(find.byKey(const Key('restaurant-order-newer')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cancel-order')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cancel-order-keep')));
      await tester.pumpAndSettle();
      expect(gateway.calls, 0);
      expect(find.text('Mark as collected (enter code)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('cancel-order')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cancel-reason-sold_out')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cancel-order-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('This order cannot be cancelled.'), findsOneWidget);
      expect(find.text("Cancel Sara's order?"), findsOneWidget);
    },
  );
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

class RecordingCancel implements CancelOrderGateway {
  String? orderId;
  String? reason;
  String? note;
  Object? error;
  int calls = 0;

  @override
  Future<void> cancel({
    required String orderId,
    required String reason,
    String? note,
  }) async {
    calls += 1;
    this.orderId = orderId;
    this.reason = reason;
    this.note = note;
    final failure = error;
    if (failure != null) {
      throw failure;
    }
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
  CancelOrderGateway? cancel,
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
        cancelOrderGatewayProvider.overrideWithValue(
          cancel ?? RecordingCancel(),
        ),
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
