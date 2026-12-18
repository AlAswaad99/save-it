import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/business/listings/data/supabase_listing_form_repository.dart';
import 'package:save_it/features/business/listings/domain/listing_form.dart';
import 'package:save_it/features/business/listings/domain/listing_form_repository.dart';
import 'package:save_it/features/business/listings/presentation/listing_form_screen.dart';
import 'package:save_it/l10n/app_localizations.dart';

void main() {
  test(
    'a discount under the minimum and a quantity under reserved are blocked',
    () {
      const low = ListingPrices(
        originalFils: 4000,
        discountedFils: 3000,
        quantity: 1,
        reserved: 2,
        minDiscount: 0.5,
      );
      expect(low.discountTooSmall, isTrue);
      expect(low.percentOff, 25);
      expect(low.quantityTooLow, isTrue);
      expect(low.canSave, isFalse);
      expect(formatFils(low.maxDiscountedFils!), 'AED 20.00');

      const ok = ListingPrices(
        originalFils: 4000,
        discountedFils: 1500,
        quantity: 6,
        reserved: 2,
        minDiscount: 0.5,
      );
      expect(ok.discountTooSmall, isFalse);
      expect(ok.percentOff, 63);
      expect(ok.canSave, isTrue);
    },
  );

  testWidgets('the form shows both errors and will not save', (tester) async {
    final repository = _MemoryForms();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingFormRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ListingFormScreen(listingId: 'listing-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Discount must be at least 50%'), findsOneWidget);
    expect(
      find.text('For AED 40.00, the price can be AED 20.00 or less.'),
      findsOneWidget,
    );
    expect(find.text('25% off'), findsOneWidget);
    expect(
      find.text("Quantity can't be lower than 2 already reserved"),
      findsNothing,
    );

    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(
      find.text("Quantity can't be lower than 2 already reserved"),
      findsOneWidget,
    );

    final button = tester.widget<SaveItButton>(
      find.widgetWithText(SaveItButton, 'Publish', skipOffstage: false),
    );
    expect(button.onPressed, isNull);
    expect(repository.saved, isNull);
  });
}

class _MemoryForms implements ListingFormRepository {
  ListingSave? saved;

  @override
  Future<ListingFormSeed> load(String? listingId) async {
    return ListingFormSeed(
      categories: const [CatalogChoice(id: 6, name: 'Bakery')],
      tags: const [
        CatalogChoice(id: 1, name: 'Vegetarian'),
        CatalogChoice(id: 2, name: 'Vegan'),
      ],
      minDiscount: 0.5,
      date: '2026-11-23',
      listing: ListingDraft(
        id: listingId!,
        name: 'Croissant box',
        categoryId: 6,
        tagIds: const [1],
        originalFils: 4000,
        discountedFils: 3000,
        quantity: 2,
        reserved: 2,
      ),
    );
  }

  @override
  Future<String> save(ListingSave input) async {
    saved = input;
    return input.listingId ?? 'new-listing';
  }

  @override
  Future<void> publish(String listingId) async {}
}
