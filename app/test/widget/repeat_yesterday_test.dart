import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/features/business/listings/data/supabase_repeat_yesterday_repository.dart';
import 'package:save_it/features/business/listings/domain/repeat_yesterday_repository.dart';
import 'package:save_it/features/business/listings/domain/yesterday_copy.dart';
import 'package:save_it/features/business/listings/presentation/repeat_yesterday_screen.dart';
import 'package:save_it/l10n/app_localizations.dart';

void main() {
  YesterdayCopy copy(String id, String name) {
    return YesterdayCopy(
      id: id,
      name: name,
      categoryId: 6,
      originalFils: 4000,
      discountedFils: 1500,
      quantity: 6,
    );
  }

  testWidgets('publish all sends the copied draft ids', (tester) async {
    final published = <List<String>>[];
    final router = GoRouter(
      initialLocation: '/business/listings/repeat',
      routes: [
        GoRoute(
          path: '/business/listings',
          builder: (context, state) =>
              const Scaffold(body: Text('listings home')),
        ),
        GoRoute(
          path: '/business/listings/repeat',
          builder: (context, state) => const RepeatYesterdayScreen(),
        ),
        GoRoute(
          path: '/business/listings/:id',
          builder: (context, state) =>
              Scaffold(body: Text('edit ${state.pathParameters['id']}')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repeatYesterdayRepositoryProvider.overrideWithValue(
            _MemoryRepeat(
              copies: [copy('a', 'Croissant box'), copy('b', 'Cinnamon rolls')],
              published: published,
            ),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Draft', skipOffstage: false), findsNWidgets(2));
    expect(
      find.text(
        "Yesterday's 2 listings are copied as drafts. Review them, then publish.",
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Publish all (2)'));
    await tester.pumpAndSettle();
    expect(published, [
      ['a', 'b'],
    ]);
    expect(find.text('listings home'), findsOneWidget);
  });

  testWidgets('an empty copy explains that yesterday had nothing live', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repeatYesterdayRepositoryProvider.overrideWithValue(
            _MemoryRepeat(copies: const [], published: []),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepeatYesterdayScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nothing to repeat'), findsOneWidget);
    expect(find.textContaining('no listings from yesterday'), findsOneWidget);
    expect(find.text('Add listing'), findsOneWidget);
    expect(find.textContaining('Publish all'), findsNothing);
  });
}

class _MemoryRepeat implements RepeatYesterdayRepository {
  _MemoryRepeat({required this.copies, required this.published});

  final List<YesterdayCopy> copies;
  final List<List<String>> published;

  @override
  Future<List<YesterdayCopy>> copy() async => copies;

  @override
  Future<void> publishAll(List<String> listingIds) async {
    published.add(listingIds);
  }
}
