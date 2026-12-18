import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:save_it/features/business/listings/application/listings_provider.dart';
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
