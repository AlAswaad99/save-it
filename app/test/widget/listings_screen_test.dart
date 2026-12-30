import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/router/app_router.dart';
import 'package:save_it/core/theme/app_theme.dart';
import 'package:save_it/features/business/listings/application/listing_form_provider.dart';
import 'package:save_it/features/business/listings/application/listings_provider.dart';
import 'package:save_it/features/business/listings/data/supabase_repeat_yesterday_repository.dart';
import 'package:save_it/features/business/listings/domain/listing_form_repository.dart';
import 'package:save_it/features/business/listings/domain/repeat_yesterday_repository.dart';
import 'package:save_it/features/business/listings/domain/yesterday_copy.dart';
import 'package:save_it/features/business/listings/domain/listing_badge.dart';
import 'package:save_it/features/business/listings/presentation/listings_screen.dart';
import 'package:save_it/features/business/listings/presentation/remove_listing_dialog.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';
import 'package:save_it/features/business/today/domain/today_summary.dart';
import 'package:save_it/l10n/app_localizations.dart';

void main() {
  RestaurantListing row(String name, String badge, {int reserved = 0}) {
    return RestaurantListing(
      id: name,
      name: name,
      categoryId: 6,
      originalFils: 4000,
      discountedFils: 1500,
      quantity: 6,
      reserved: reserved,
      photoPath: null,
      badge: badge,
    );
  }

  testWidgets('Today opens copied drafts and publishes only remaining items', (
    tester,
  ) async {
    final repository = _Copies(['rolls', 'tarts']);
    await _openBusiness(tester, '/business/today', repository);
    await tester.tap(find.text('Repeat yesterday'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('repeat-yesterday')), findsOneWidget);
    expect(find.text('Publish all (2)'), findsOneWidget);

    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit listing'), findsOneWidget);
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(find.text('rolls'), findsNothing);
    expect(find.text('Publish all (1)'), findsOneWidget);
    await tester.tap(find.text('Publish all (1)'));
    await tester.pumpAndSettle();
    expect(repository.published, ['rolls', 'tarts']);
    expect(find.byKey(const Key('business-listings')), findsOneWidget);
  });

  testWidgets('Listings explains an empty yesterday and offers a new listing', (
    tester,
  ) async {
    await _openBusiness(tester, '/business/listings', _Copies([]));
    await tester.tap(find.text('Repeat yesterday'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to repeat'), findsOneWidget);
    expect(find.textContaining('no listings from yesterday'), findsOneWidget);
    expect(find.textContaining('Publish all'), findsNothing);
    await tester.tap(find.text('Add listing'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('listing-form')), findsOneWidget);
    expect(find.text('Edit listing'), findsNothing);
  });

  testWidgets('draft, live, sold out, and hidden badges are shown', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          businessHomeProvider.overrideWith(
            (ref) async => BusinessHome(
              restaurantName: 'Olive Grove Bakery',
              summary: TodaySummary(
                status: 'active',
                supportEmail: 'contact@arisehub.org',
                date: DateTime.utc(2026, 10, 29),
                windowStart: null,
                windowEnd: null,
                liveListings: 0,
                itemsLeft: 0,
                reserved: 0,
                collected: 0,
              ),
            ),
          ),
          restaurantListingsProvider.overrideWith(
            (ref) async => [
              row('Croissant box', 'live'),
              row('Cinnamon rolls', 'sold_out'),
              row('Fruit tart', 'draft'),
              row('Old loaf', 'hidden'),
            ],
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ListingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Live', skipOffstage: false), findsOneWidget);
    expect(find.text('Sold out', skipOffstage: false), findsOneWidget);
    expect(find.text('Draft', skipOffstage: false), findsOneWidget);
    expect(find.text('Hidden', skipOffstage: false), findsOneWidget);
  });

  testWidgets('remove asks for confirmation and keeps the reserved order', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () => confirmRemoveListing(
                  context,
                  name: 'Croissant box',
                  reserved: 1,
                ),
                child: const Text('Open'),
              ),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Remove Croissant box?'), findsOneWidget);
    expect(
      find.text(
        '1 reserved order stays active. The customer can still collect it today.',
      ),
      findsOneWidget,
    );
    expect(find.text('Remove listing'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Remove Croissant box?'), findsNothing);
  });
}

class _Copies implements RepeatYesterdayRepository {
  _Copies(this.remaining);

  final List<String> remaining;
  final published = <String>[];

  @override
  Future<List<YesterdayCopy>> copy() async => [
    for (final id in remaining)
      YesterdayCopy(
        id: id,
        name: id,
        categoryId: 6,
        originalFils: 4000,
        discountedFils: 1500,
        quantity: 3,
      ),
  ];

  @override
  Future<void> publishAll(List<String> listingIds) async {
    published.addAll(listingIds);
    remaining.removeWhere(listingIds.contains);
  }
}

Future<void> _openBusiness(
  WidgetTester tester,
  String route,
  _Copies repository,
) async {
  await tester.binding.setSurfaceSize(const Size(430, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(
    initialLocation: route,
    routes: buildAppRoutes(isDev: false),
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        businessHomeProvider.overrideWith(
          (ref) async => BusinessHome(
            restaurantName: 'Olive Grove Bakery',
            summary: TodaySummary(
              status: 'active',
              supportEmail: 'contact@arisehub.org',
              date: DateTime.utc(2026, 10, 29),
              windowStart: DateTime.utc(2026, 10, 29, 16),
              windowEnd: DateTime.utc(2026, 10, 29, 17, 30),
              liveListings: 0,
              itemsLeft: 0,
              reserved: 0,
              collected: 0,
            ),
          ),
        ),
        restaurantListingsProvider.overrideWith((ref) async => []),
        repeatYesterdayRepositoryProvider.overrideWithValue(repository),
        listingFormSeedProvider.overrideWith(
          (ref, id) async => ListingFormSeed(
            categories: const [CatalogChoice(id: 6, name: 'Bakery')],
            tags: const [],
            minDiscount: 0.5,
            date: '2026-10-29',
            listing: id == null
                ? null
                : ListingDraft(
                    id: id,
                    name: id,
                    categoryId: 6,
                    tagIds: const [],
                    originalFils: 4000,
                    discountedFils: 1500,
                    quantity: 3,
                    reserved: 0,
                  ),
          ),
        ),
        publishListingProvider.overrideWith(
          (ref) =>
              (draft) => repository.publishAll([draft.listingId!]),
        ),
      ],
      child: MaterialApp.router(
        theme: buildAppTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
