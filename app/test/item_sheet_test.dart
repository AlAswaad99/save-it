import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:save_it/features/restaurant/domain/restaurant_page.dart';
import 'package:save_it/features/restaurant/presentation/item_sheet.dart';
import 'package:save_it/l10n/app_localizations.dart';

void main() {
  test('the cap is the smaller of the limit and the stock', () {
    expect(stepperCap(limit: 2, available: 4), 2);
    expect(stepperCap(limit: 2, available: 1), 1);
    expect(stepperCap(limit: 2, available: 0), 0);
  });

  testWidgets('the stepper never passes the cap', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: ItemSheet(
            restaurantName: 'Olive Grove Bakery',
            maxUnits: 2,
            listing: RestaurantListing(
              id: 'croissant',
              name: 'Croissant box',
              categoryId: 6,
              category: 'Bakery',
              tags: [],
              originalPrice: 40,
              price: 15,
              available: 4,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
    expect(find.text('Max 2 per order'), findsOneWidget);
    expect(find.textContaining('62% off'), findsOneWidget);

    await tester.tap(find.byKey(const Key('stepper-plus')));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('stepper-plus')));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsNothing);

    await tester.tap(find.byKey(const Key('stepper-minus')));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('stepper-minus')));
    await tester.pump();
    expect(find.text('0'), findsNothing);
  });
}
