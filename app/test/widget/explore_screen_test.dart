import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/features/discovery/data/supabase_discovery_repository.dart';
import 'package:save_it/features/discovery/domain/discovery_filter.dart';
import 'package:save_it/features/discovery/domain/discovery_repository.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/discovery/presentation/explore_screen.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/search_origin.dart';
import 'package:save_it/features/orders/data/supabase_customer_status_repository.dart';
import 'package:save_it/features/orders/domain/customer_status_repository.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/customer_status_fakes.dart';
import '../fakes/origin_store_fakes.dart';

void main() {
  testWidgets('cards show distance, pickup window, price and items left', (
    tester,
  ) async {
    final store = MemoryOriginStore()
      ..origin = SearchOrigin(
        latitude: 24.45,
        longitude: 54.37,
        isGps: false,
        fixedAt: DateTime.utc(2026, 11, 23),
        areaName: 'Al Reem Island',
      );
    final repository = _FakeDiscovery();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          originStoreProvider.overrideWithValue(store),
          discoveryRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            initialLocation: '/explore',
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => const ExploreScreen(),
              ),
              GoRoute(
                path: '/area',
                builder: (context, state) => const SizedBox(),
              ),
              GoRoute(
                path: '/restaurant/:id',
                builder: (context, state) =>
                    const SizedBox(key: Key('restaurant')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Showing food near'), findsOneWidget);
    expect(find.text('Al Reem Island'), findsOneWidget);
    expect(find.text('Search restaurants'), findsOneWidget);
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Salads'), findsOneWidget);
    expect(find.text('1 restaurant within 10 km'), findsOneWidget);
    expect(find.text('Nearest first'), findsOneWidget);
    expect(find.text('Saffron Table'), findsOneWidget);
    expect(find.text('1.2 km'), findsOneWidget);
    expect(find.text('Pickup 20:00 to 21:30'), findsOneWidget);
    expect(find.text('From AED 10'), findsOneWidget);
    expect(find.text('6 left'), findsOneWidget);
    expect(find.byKey(const Key('noshow-warning-slot')), findsOneWidget);
    expect(repository.calls, 1);

    await tester.fling(
      find.byKey(const Key('explore-list')),
      const Offset(0, 400),
      1200,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(repository.calls, greaterThan(1));
  });

  testWidgets('a warned customer can dismiss the no-show banner', (
    tester,
  ) async {
    final store = MemoryOriginStore()
      ..origin = SearchOrigin(
        latitude: 24.45,
        longitude: 54.37,
        isGps: false,
        fixedAt: DateTime.utc(2026, 11, 23),
        areaName: 'Al Reem Island',
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          originStoreProvider.overrideWithValue(store),
          discoveryRepositoryProvider.overrideWithValue(_FakeDiscovery()),
          appSessionProvider.overrideWith(_CustomerSession.new),
          customerStatusRepositoryProvider.overrideWithValue(
            const FixedCustomerStatusRepository(
              CustomerStatus(
                status: 'warned',
                noshowCount: 2,
                warnAt: 2,
                suspendAt: 3,
              ),
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ExploreScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        "You've missed 2 pickups. One more and reservations will be paused.",
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('dismiss-noshow')));
    await tester.pumpAndSettle();
    expect(find.textContaining("You've missed"), findsNothing);
    expect(find.byKey(const Key('noshow-warning-slot')), findsOneWidget);
  });
}

class _CustomerSession extends AppSessionController {
  @override
  AppSession build() => const AppSession.customer(profileComplete: true);
}

class _FakeDiscovery implements DiscoveryRepository {
  int calls = 0;

  @override
  Future<DiscoveryPage> load({
    required SearchOrigin origin,
    required DiscoveryFilter filter,
  }) async {
    calls += 1;
    return DiscoveryPage(
      radiusM: 10000,
      categories: const [MenuCategory(id: 1, name: 'Salads')],
      tags: const [DietaryTag(id: 4, name: 'Contains nuts')],
      restaurants: [
        NearbyRestaurant(
          id: 'saffron',
          name: 'Saffron Table',
          distanceM: 1200,
          windowStart: DateTime.utc(2026, 11, 23, 16),
          windowEnd: DateTime.utc(2026, 11, 23, 17, 30),
          minPrice: 10,
          itemsLeft: 6,
        ),
      ],
    );
  }
}
