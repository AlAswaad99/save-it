import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/features/basket/application/basket_controller.dart';
import 'package:save_it/features/basket/data/basket_store.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/search_origin.dart';
import 'package:save_it/features/restaurant/data/supabase_restaurant_repository.dart';
import 'package:save_it/features/restaurant/domain/restaurant_page.dart';
import 'package:save_it/features/restaurant/domain/restaurant_repository.dart';
import 'package:save_it/features/restaurant/presentation/restaurant_screen.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/basket_store_fakes.dart';
import '../fakes/origin_store_fakes.dart';

void main() {
  const line = BasketLine(
    listingId: 'croissant',
    qty: 2,
    name: 'Croissant box',
    price: '15.00',
  );

  test(
    'the basket survives a new scope and blocks a second restaurant',
    () async {
      final store = MemoryBasketStore();
      final first = ProviderContainer(
        overrides: [basketStoreProvider.overrideWithValue(store)],
      );
      addTearDown(first.dispose);
      await first.read(basketProvider.future);

      final added = await first
          .read(basketProvider.notifier)
          .tryAdd(
            restaurantId: 'olive',
            restaurantName: 'Olive Grove Bakery',
            line: line,
          );
      expect(added, isTrue);

      final blocked = await first
          .read(basketProvider.notifier)
          .tryAdd(
            restaurantId: 'saffron',
            restaurantName: 'Saffron Table',
            line: const BasketLine(
              listingId: 'salad',
              qty: 1,
              name: 'Garden salad',
              price: '10.00',
            ),
          );
      expect(blocked, isFalse);
      expect(first.read(basketProvider).requireValue.restaurantId, 'olive');

      final second = ProviderContainer(
        overrides: [basketStoreProvider.overrideWithValue(store)],
      );
      addTearDown(second.dispose);
      final restored = await second.read(basketProvider.future);
      expect(restored.restaurantName, 'Olive Grove Bakery');
      expect(restored.lines.single.qty, 2);
      expect(restored.total, 30);
    },
  );

  test('reconcile lowers a quantity to the stock and the limit', () async {
    final store = MemoryBasketStore();
    final container = ProviderContainer(
      overrides: [basketStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    await container.read(basketProvider.future);
    await container
        .read(basketProvider.notifier)
        .tryAdd(
          restaurantId: 'olive',
          restaurantName: 'Olive Grove Bakery',
          line: const BasketLine(
            listingId: 'croissant',
            qty: 5,
            name: 'Croissant box',
            price: '15.00',
          ),
        );

    await container
        .read(basketProvider.notifier)
        .reconcile(
          restaurantId: 'olive',
          maxUnits: 2,
          availableByListing: {'croissant': 1},
        );

    expect(container.read(basketProvider).requireValue.lines.single.qty, 1);
  });

  testWidgets('a second restaurant asks before clearing the basket', (
    tester,
  ) async {
    final store = MemoryBasketStore()
      ..basket = const Basket(
        restaurantId: 'saffron',
        restaurantName: 'Saffron Table',
        lines: [
          BasketLine(
            listingId: 'salad',
            qty: 1,
            name: 'Garden salad',
            price: '10.00',
          ),
        ],
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          basketStoreProvider.overrideWithValue(store),
          originStoreProvider.overrideWithValue(
            MemoryOriginStore()
              ..origin = SearchOrigin(
                latitude: 24.45,
                longitude: 54.37,
                isGps: false,
                fixedAt: DateTime.utc(2026, 11, 23),
              ),
          ),
          restaurantRepositoryProvider.overrideWithValue(_Olive()),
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
              GoRoute(
                path: '/basket',
                builder: (context, state) => const SizedBox(key: Key('basket')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Croissant box'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to basket · AED 15'));
    await tester.pumpAndSettle();

    expect(find.text('Start a new basket?'), findsOneWidget);
    expect(find.textContaining('Saffron Table'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.basket.restaurantId, 'saffron');

    await tester.tap(find.text('Croissant box'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to basket · AED 15'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear and add'));
    await tester.pumpAndSettle();

    expect(store.basket.restaurantId, 'olive');
    expect(find.text('1 item · AED 15'), findsOneWidget);
  });
}

class _Olive implements RestaurantRepository {
  @override
  Future<RestaurantPageData> load(String restaurantId) async {
    return RestaurantPageData(
      detail: RestaurantDetail(
        id: 'olive',
        name: 'Olive Grove Bakery',
        isClosed: false,
        latitude: 24.49,
        longitude: 54.40,
        opensAt: '07:00',
        closesAt: '22:00',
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
