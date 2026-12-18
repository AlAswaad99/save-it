import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/router/app_router.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';
import 'package:save_it/features/business/today/domain/today_summary.dart';
import 'package:save_it/features/profile/data/external_links.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/external_links_fakes.dart';

void main() {
  Future<void> open(WidgetTester tester, BusinessHome home) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [businessHomeProvider.overrideWith((ref) async => home)],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            initialLocation: '/business/today',
            routes: buildAppRoutes(isDev: false),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a day with no window shows zeros from the summary', (
    tester,
  ) async {
    await open(
      tester,
      BusinessHome(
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
    );

    expect(find.text('Olive Grove Bakery'), findsOneWidget);
    expect(find.text("Set today's pickup window"), findsOneWidget);
    expect(find.text('Thursday 29 October'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(4));
    expect(find.text('Live listings'), findsOneWidget);
    expect(find.text('Items left'), findsOneWidget);
    expect(find.text('Reserved orders'), findsOneWidget);
    expect(find.text('Collected'), findsOneWidget);
    expect(find.byKey(const Key('cancellation-warning')), findsNothing);
  });

  testWidgets('three cancellations warn without pausing the restaurant', (
    tester,
  ) async {
    await open(
      tester,
      BusinessHome(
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
          cancellationWarning: true,
        ),
      ),
    );

    expect(find.byKey(const Key('cancellation-warning')), findsOneWidget);
    expect(
      find.text(
        'Cancellations are adding up. Another one can pause the restaurant.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('business-paused')), findsNothing);
  });

  testWidgets('counts and the window match today_summary', (tester) async {
    await open(
      tester,
      BusinessHome(
        restaurantName: 'Olive Grove Bakery',
        summary: TodaySummary(
          status: 'active',
          supportEmail: 'contact@arisehub.org',
          date: DateTime.utc(2026, 10, 29),
          windowStart: DateTime.utc(2026, 10, 29, 16),
          windowEnd: DateTime.utc(2026, 10, 29, 17, 30),
          liveListings: 3,
          itemsLeft: 9,
          reserved: 2,
          collected: 1,
        ),
      ),
    );

    expect(find.text('20:00 to 21:30'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text("Set today's pickup window"), findsNothing);

    await tester.tap(find.text('Listings'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('business-listings')), findsOneWidget);

    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('business-scan')), findsOneWidget);
  });

  testWidgets('a paused restaurant keeps orders and blocks listing actions', (
    tester,
  ) async {
    final links = MemoryExternalLinks();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          businessHomeProvider.overrideWith(
            (ref) async => BusinessHome(
              restaurantName: 'Olive Grove Bakery',
              summary: TodaySummary(
                status: 'suspended',
                supportEmail: 'help@example.com',
                date: DateTime.utc(2026, 10, 29),
                windowStart: DateTime.utc(2026, 10, 29, 16),
                windowEnd: DateTime.utc(2026, 10, 29, 17, 30),
                liveListings: 1,
                itemsLeft: 4,
                reserved: 1,
                collected: 0,
              ),
            ),
          ),
          externalLinksProvider.overrideWithValue(links),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            initialLocation: '/business/today',
            routes: buildAppRoutes(isDev: false),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('business-paused')), findsOneWidget);
    expect(
      find.text(
        'Your restaurant is paused by Save It. Existing orders can still be collected. Contact ',
      ),
      findsOneWidget,
    );
    expect(find.text('Reserved orders can still be collected'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(
      tester
          .widget<SaveItButton>(
            find.widgetWithText(
              SaveItButton,
              'Add listing',
              skipOffstage: false,
            ),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<SaveItButton>(
            find.widgetWithText(
              SaveItButton,
              'Repeat yesterday',
              skipOffstage: false,
            ),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.text('help@example.com'));
    await tester.pump();
    expect(links.mailed, 'help@example.com');

    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('business-scan')), findsOneWidget);

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('business-orders')), findsOneWidget);
  });
}
