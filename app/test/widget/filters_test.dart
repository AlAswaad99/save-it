import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/features/discovery/data/supabase_discovery_repository.dart';
import 'package:save_it/features/discovery/domain/discovery_filter.dart';
import 'package:save_it/features/discovery/domain/discovery_repository.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/discovery/presentation/explore_screen.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/search_origin.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/origin_store_fakes.dart';

void main() {
  testWidgets('an empty area offers another area', (tester) async {
    await _pump(tester, _ScriptedDiscovery((filter) => const []));
    expect(find.text('No food near you right now'), findsOneWidget);
    expect(find.text('Change area'), findsOneWidget);
  });

  testWidgets('a search with no match can be cleared', (tester) async {
    final repository = _ScriptedDiscovery(
      (filter) => filter.query.trim().isEmpty ? [_restaurant] : const [],
    );
    await _pump(tester, repository);

    await tester.enterText(find.byKey(const Key('explore-search')), 'sushi');
    await tester.pumpAndSettle();
    expect(find.text('No restaurants match'), findsOneWidget);

    await tester.tap(find.text('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Saffron Table'), findsOneWidget);
    expect(repository.last?.query, isEmpty);
  });

  testWidgets('category and dietary filters combine and clear', (tester) async {
    final repository = _ScriptedDiscovery((filter) {
      final combined = filter.categoryId == 6 && filter.tagIds.contains(4);
      if (!filter.isOpen) {
        return [_restaurant];
      }
      return combined ? [_restaurant] : const [];
    });
    await _pump(tester, repository);

    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bakery').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('No nuts'));
    await tester.pumpAndSettle();
    expect(find.text('Show results (1)'), findsOneWidget);

    await tester.tap(find.text('Show results (1)'));
    await tester.pumpAndSettle();
    expect(repository.last?.categoryId, 6);
    expect(repository.last?.tagIds, [4]);

    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show results (1)'));
    await tester.pumpAndSettle();
    expect(repository.last?.categoryId, isNull);
    expect(repository.last?.tagIds, isEmpty);
  });
}

final _restaurant = NearbyRestaurant(
  id: 'saffron',
  name: 'Saffron Table',
  distanceM: 1200,
  windowStart: DateTime.utc(2026, 11, 23, 16),
  windowEnd: DateTime.utc(2026, 11, 23, 17, 30),
  minPrice: 10,
  itemsLeft: 6,
);

const _categories = [
  MenuCategory(id: 1, name: 'Salads'),
  MenuCategory(id: 6, name: 'Bakery'),
];

const _tags = [DietaryTag(id: 4, name: 'Contains nuts')];

Future<void> _pump(WidgetTester tester, DiscoveryRepository repository) {
  final store = MemoryOriginStore()
    ..origin = SearchOrigin(
      latitude: 24.45,
      longitude: 54.37,
      isGps: false,
      fixedAt: DateTime.utc(2026, 11, 23),
      areaName: 'Mussafah',
    );
  return tester
      .pumpWidget(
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
                  builder: (context, state) => const SizedBox(key: Key('area')),
                ),
              ],
            ),
          ),
        ),
      )
      .then((_) => tester.pumpAndSettle());
}

class _ScriptedDiscovery implements DiscoveryRepository {
  _ScriptedDiscovery(this._match);

  final List<NearbyRestaurant> Function(DiscoveryFilter filter) _match;
  DiscoveryFilter? last;

  @override
  Future<DiscoveryPage> load({
    required SearchOrigin origin,
    required DiscoveryFilter filter,
  }) async {
    last = filter;
    return DiscoveryPage(
      radiusM: 10000,
      categories: _categories,
      tags: _tags,
      restaurants: _match(filter),
    );
  }
}
