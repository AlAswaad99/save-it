import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/features/business/pickup_window/data/supabase_pickup_window_repository.dart';
import 'package:save_it/features/business/pickup_window/domain/pickup_times.dart';
import 'package:save_it/features/business/pickup_window/domain/pickup_window_repository.dart';
import 'package:save_it/features/business/pickup_window/presentation/pickup_window_screen.dart';
import 'package:save_it/l10n/app_localizations.dart';

void main() {
  final openDay = PickupRange(
    closed: false,
    overnight: false,
    opens: const ClockTime(7, 0),
    closes: const ClockTime(22, 0),
    earliest: const ClockTime(16, 0),
    latest: const ClockTime(23, 30),
  );

  test('pickers stay inside opening hours and the pickup bounds', () {
    final starts = openDay.starts();
    expect(starts.first.label, '16:00');
    expect(starts.last.label, '21:30');
    expect(starts.map((time) => time.label), isNot(contains('15:30')));
    expect(starts.map((time) => time.label), isNot(contains('22:00')));

    final ends = openDay.endsAfter(const ClockTime(20, 0));
    expect(ends.first.label, '20:30');
    expect(ends.last.label, '22:00');
    expect(ends.map((time) => time.label), isNot(contains('20:00')));
    expect(ends.map((time) => time.label), isNot(contains('22:30')));
  });

  test('a closed day and an overnight close use the right bound', () {
    const closed = PickupRange(
      closed: true,
      overnight: false,
      opens: null,
      closes: null,
      earliest: ClockTime(16, 0),
      latest: ClockTime(23, 30),
    );
    expect(closed.starts(), isEmpty);

    const overnight = PickupRange(
      closed: false,
      overnight: true,
      opens: ClockTime(18, 0),
      closes: ClockTime(2, 0),
      earliest: ClockTime(16, 0),
      latest: ClockTime(23, 30),
    );
    expect(overnight.starts().first.label, '18:00');
    expect(overnight.endsAfter(const ClockTime(23, 0)).last.label, '23:30');
  });

  testWidgets('the screen only offers valid times and shows a server error', (
    tester,
  ) async {
    final repository = _MemoryPickup(
      PickupWindowDraft(
        date: DateTime.utc(2026, 10, 29),
        range: openDay,
        start: null,
        end: null,
      ),
    );
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('07:00 to 22:00'), findsOneWidget);
    expect(find.text('16:00 to 23:30'), findsOneWidget);

    await tester.tap(find.widgetWithText(InkWell, '–').first);
    await tester.pumpAndSettle();
    expect(find.text('15:30', skipOffstage: false), findsNothing);
    expect(find.text('22:00', skipOffstage: false), findsNothing);
    await tester.tap(find.text('16:00'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(InkWell, '–'));
    await tester.pumpAndSettle();
    expect(find.text('22:30', skipOffstage: false), findsNothing);
    expect(find.text('16:00', skipOffstage: false), findsOneWidget);
    await tester.tap(find.text('16:30'));
    await tester.pumpAndSettle();

    repository.error = const AppException('SI012');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('That pickup window clashes with orders already reserved.'),
      findsOneWidget,
    );

    repository.error = null;
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repository.savedStart?.label, '16:00');
    expect(repository.savedEnd?.label, '16:30');
  });
}

Widget _app(_MemoryPickup repository) {
  return ProviderScope(
    overrides: [pickupWindowRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: GoRouter(
        initialLocation: '/business/pickup-window',
        routes: [
          GoRoute(
            path: '/business/today',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/business/pickup-window',
            builder: (context, state) => const PickupWindowScreen(),
          ),
        ],
      ),
    ),
  );
}

class _MemoryPickup implements PickupWindowRepository {
  _MemoryPickup(this.draft);

  final PickupWindowDraft draft;
  AppException? error;
  ClockTime? savedStart;
  ClockTime? savedEnd;

  @override
  Future<PickupWindowDraft> load() async => draft;

  @override
  Future<void> save(ClockTime start, ClockTime end) async {
    if (error != null) {
      throw error!;
    }
    savedStart = start;
    savedEnd = end;
  }
}
