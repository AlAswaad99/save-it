import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/search_origin.dart';
import 'package:save_it/features/profile/data/external_links.dart';
import 'package:save_it/features/restaurant/data/supabase_restaurant_repository.dart';
import 'package:save_it/features/restaurant/domain/restaurant_page.dart';
import 'package:save_it/features/restaurant/domain/restaurant_repository.dart';
import 'package:save_it/features/restaurant/presentation/restaurant_screen.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/external_links_fakes.dart';
import '../fakes/origin_store_fakes.dart';

void main() {
  testWidgets('directions opens the maps app at the restaurant', (
    tester,
  ) async {
    final links = MemoryExternalLinks();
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
          externalLinksProvider.overrideWithValue(links),
          restaurantRepositoryProvider.overrideWithValue(_FakeRestaurant()),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            initialLocation: '/restaurant/olive',
            routes: [
              GoRoute(
                path: '/restaurant/:id',
                builder: (context, state) =>
                    RestaurantScreen(restaurantId: state.pathParameters['id']!),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Olive Grove Bakery'), findsOneWidget);
    expect(find.text('Opening hours today 07:00 to 22:00'), findsOneWidget);
    expect(find.text('Croissant box'), findsOneWidget);
    expect(find.text('4 left'), findsOneWidget);

    await tester.tap(find.byKey(const Key('directions')));
    await tester.pump();

    expect(links.latitude, 24.4936);
    expect(links.longitude, 54.40784);
  });
}

class _FakeRestaurant implements RestaurantRepository {
  @override
  Future<RestaurantPageData> load(String restaurantId) async {
    return RestaurantPageData(
      detail: RestaurantDetail(
        id: restaurantId,
        name: 'Olive Grove Bakery',
        address: 'Shams Boutik',
        areaName: 'Al Reem Island',
        latitude: 24.4936,
        longitude: 54.40784,
        opensAt: '07:00',
        closesAt: '22:00',
        isClosed: false,
        windowStart: DateTime.utc(2026, 11, 23, 16),
        windowEnd: DateTime.utc(2026, 11, 23, 17, 30),
      ),
      menu: const RestaurantMenu(
        maxUnits: 2,
        listings: [
          RestaurantListing(
            id: 'croissant',
            name: 'Croissant box',
            categoryId: 6,
            category: 'Bakery',
            tags: [],
            originalPrice: 40,
            price: 15,
            available: 4,
          ),
        ],
      ),
    );
  }
}
