import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/features/discovery/data/supabase_discovery_repository.dart';
import 'package:save_it/features/discovery/domain/discovery_filter.dart';
import 'package:save_it/features/discovery/domain/discovery_repository.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/discovery/presentation/explore_screen.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/search_origin.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/connectivity_fakes.dart';
import '../fakes/origin_store_fakes.dart';

void main() {
  testWidgets('the first load shows skeleton cards', (tester) async {
    await _pump(tester, repository: _HangingDiscovery(), online: true);
    await tester.pump();

    expect(find.byKey(const Key('explore-skeleton')), findsOneWidget);
    expect(find.text('Showing food near'), findsOneWidget);
    expect(find.text('Saffron Table'), findsNothing);
  });

  testWidgets('offline keeps the last list and says so', (tester) async {
    await _pump(tester, repository: _ReadyDiscovery(), online: false);
    await tester.pumpAndSettle();

    expect(
      find.text('No internet connection. Showing what was last loaded.'),
      findsOneWidget,
    );
    expect(find.text('Saffron Table'), findsOneWidget);
  });

  testWidgets('offline with nothing loaded asks to check the connection', (
    tester,
  ) async {
    await _pump(tester, repository: _FailingDiscovery(), online: false);
    await tester.pumpAndSettle();

    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);
    expect(find.text('Saffron Table'), findsNothing);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required DiscoveryRepository repository,
  required bool online,
}) {
  final store = MemoryOriginStore()
    ..origin = SearchOrigin(
      latitude: 24.45,
      longitude: 54.37,
      isGps: false,
      fixedAt: DateTime.utc(2026, 11, 23),
      areaName: 'Al Reem Island',
    );
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        originStoreProvider.overrideWithValue(store),
        discoveryRepositoryProvider.overrideWithValue(repository),
        connectivitySourceProvider.overrideWithValue(FixedConnectivity(online)),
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
          ],
        ),
      ),
    ),
  );
}

class _HangingDiscovery implements DiscoveryRepository {
  @override
  Future<DiscoveryPage> load({
    required SearchOrigin origin,
    required DiscoveryFilter filter,
  }) {
    return Completer<DiscoveryPage>().future;
  }
}

class _FailingDiscovery implements DiscoveryRepository {
  @override
  Future<DiscoveryPage> load({
    required SearchOrigin origin,
    required DiscoveryFilter filter,
  }) {
    throw StateError('offline');
  }
}

class _ReadyDiscovery implements DiscoveryRepository {
  @override
  Future<DiscoveryPage> load({
    required SearchOrigin origin,
    required DiscoveryFilter filter,
  }) async {
    return DiscoveryPage(
      radiusM: 10000,
      categories: const [MenuCategory(id: 1, name: 'Salads')],
      tags: const [],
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
