import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/features/business/scan/application/pickup_attempt.dart';
import 'package:save_it/features/business/scan/data/pickup_gateway.dart';
import 'package:save_it/features/business/scan/data/pickup_scanner.dart';
import 'package:save_it/features/business/scan/domain/pickup_confirmation.dart';
import 'package:save_it/features/business/scan/domain/pickup_entry.dart';
import 'package:save_it/features/business/scan/presentation/enter_code_screen.dart';
import 'package:save_it/features/business/scan/presentation/pickup_result_screen.dart';
import 'package:save_it/features/business/scan/presentation/scan_screen.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';
import 'package:save_it/features/business/today/domain/today_summary.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/connectivity_fakes.dart';

const _payload = 'saveit:v1:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

const _collected = PickupCollected(
  orderId: 'order-1',
  customerName: 'Sara',
  items: [PassItem(name: 'Croissant box', quantity: 2, lineTotal: 30)],
  total: 30,
);

void main() {
  test('a scan payload is the whole QR string', () {
    expect(acceptedScanPayload(' $_payload '), _payload);
    expect(
      acceptedScanPayload('saveit:v1:ABCDEF0123456789abcdef0123456789'),
      'saveit:v1:ABCDEF0123456789abcdef0123456789',
    );
    expect(acceptedScanPayload('K7Q2MX'), isNull);
    expect(acceptedScanPayload('saveit:v1:short'), isNull);
    expect(acceptedScanPayload('saveit:v1:${'a' * 31}'), isNull);
  });

  test('manual entry is the six-character code', () {
    expect(manualPickupCode('k7 q2mx'), 'K7Q2MX');
    expect(manualPickupCode('K7Q2M0'), isNull);
    expect(manualPickupCode('K7Q2MO'), isNull);
  });

  test('a returned SI030 stays an error instead of a collection', () {
    expect(
      () => decodePickup({'error': 'SI030'}),
      throwsA(
        isA<AppException>().having((error) => error.code, 'code', 'SI030'),
      ),
    );
    final collected = decodePickup({
      'order_id': 'order-1',
      'customer_name': 'Sara',
      'items': [
        {'name': 'Croissant box', 'quantity': 2, 'line_total': 30},
      ],
      'total': 30,
    });
    expect(collected.customerName, 'Sara');
    expect(collected.itemCount, 2);
    expect(collected.total, 30);
  });

  testWidgets('the scanner sends the whole payload and ignores other codes', (
    tester,
  ) async {
    final scanner = ScriptedPickupScanner();
    final gateway = FakePickupGateway(_collected);
    addTearDown(scanner.dispose);
    await _pump(
      tester,
      location: '/business/scan',
      wrap: (child) => ProviderScope(
        overrides: [
          pickupScannerProvider.overrideWithValue(scanner),
          pickupGatewayProvider.overrideWithValue(gateway),
          businessHomeProvider.overrideWith((ref) async => _home),
          connectivitySourceProvider.overrideWithValue(
            const FixedConnectivity(true),
          ),
        ],
        child: child,
      ),
    );

    scanner.emit('K7Q2MX');
    await tester.pump();
    expect(gateway.calls, isEmpty);

    scanner.emit(_payload);
    await tester.pumpAndSettle();
    expect(gateway.calls, [_payload]);
    expect(find.text('Collected'), findsOneWidget);
    expect(find.text('Sara · 2 items'), findsOneWidget);
    expect(find.text('Croissant box × 2'), findsOneWidget);
  });

  testWidgets('manual entry sends the six-character code', (tester) async {
    final gateway = FakePickupGateway(_collected);
    await _pump(
      tester,
      location: '/business/scan/code',
      wrap: (child) => ProviderScope(
        overrides: [
          pickupGatewayProvider.overrideWithValue(gateway),
          businessHomeProvider.overrideWith((ref) async => _home),
          connectivitySourceProvider.overrideWithValue(
            const FixedConnectivity(true),
          ),
        ],
        child: child,
      ),
    );

    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Confirm code'),
          )
          .onPressed,
      isNull,
    );
    await tester.enterText(
      find.byKey(const Key('pickup-code-field')),
      'k7 q2mx',
    );
    await tester.pump();
    await tester.tap(find.text('Confirm code'));
    await tester.pumpAndSettle();
    expect(gateway.calls, ['K7Q2MX']);
    expect(find.text('Collected'), findsOneWidget);
  });

  testWidgets('an offline scan does not call confirm_pickup', (tester) async {
    final scanner = ScriptedPickupScanner();
    final gateway = FakePickupGateway(_collected);
    addTearDown(scanner.dispose);
    await _pump(
      tester,
      location: '/business/scan',
      wrap: (child) => ProviderScope(
        overrides: [
          pickupScannerProvider.overrideWithValue(scanner),
          pickupGatewayProvider.overrideWithValue(gateway),
          connectivitySourceProvider.overrideWithValue(
            const FixedConnectivity(false),
          ),
        ],
        child: child,
      ),
    );
    expect(
      find.text('Orders may be out of date. Scanning needs a connection.'),
      findsOneWidget,
    );
    scanner.emit(_payload);
    await tester.pump();
    expect(gateway.calls, isEmpty);
  });

  testWidgets('the torch toggle reaches the scanner', (tester) async {
    final scanner = ScriptedPickupScanner();
    addTearDown(scanner.dispose);
    await _pump(
      tester,
      location: '/business/scan',
      wrap: (child) => ProviderScope(
        overrides: [pickupScannerProvider.overrideWithValue(scanner)],
        child: child,
      ),
    );
    await tester.tap(find.byKey(const Key('scan-torch')));
    await tester.pump();
    expect(scanner.torchOn, isTrue);
  });

  testWidgets('too early shows the window start', (tester) async {
    await _pumpResult(
      tester,
      const PickupAttempt(
        submitted: _payload,
        restaurantName: 'Olive Grove Bakery',
        failure: AppException(
          'SI034',
          detail: '{"starts_at":"2026-11-23T12:00:00Z"}',
        ),
      ),
    );
    expect(
      find.text('Pick up starts at 16:00. Come back again soon!'),
      findsOneWidget,
    );
  });

  testWidgets('an unknown typed code names the restaurant', (tester) async {
    await _pumpResult(
      tester,
      const PickupAttempt(
        submitted: 'K7Q2MX',
        restaurantName: 'Olive Grove Bakery',
        failure: AppException('SI030'),
      ),
    );
    expect(find.text('Invalid code'), findsOneWidget);
    expect(find.textContaining('Olive Grove Bakery'), findsOneWidget);
    expect(find.textContaining('K7Q2MX'), findsOneWidget);
  });

  testWidgets('already collected shows the collection time', (tester) async {
    await _pumpResult(
      tester,
      const PickupAttempt(
        submitted: 'K7Q2MX',
        restaurantName: 'Olive Grove Bakery',
        failure: AppException(
          'SI031',
          detail: '{"collected_at":"2026-11-23T16:14:00Z"}',
        ),
      ),
    );
    expect(find.text('Already collected'), findsOneWidget);
    expect(find.textContaining('20:14'), findsOneWidget);
  });

  testWidgets('an expired order cannot be handed over', (tester) async {
    await _pumpResult(
      tester,
      const PickupAttempt(
        submitted: 'K7Q2MX',
        restaurantName: 'Olive Grove Bakery',
        failure: AppException('SI032'),
      ),
    );
    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('This order has expired.'), findsOneWidget);
  });

  testWidgets('a cancelled order shows the reason', (tester) async {
    await _pumpResult(
      tester,
      const PickupAttempt(
        submitted: 'K7Q2MX',
        restaurantName: 'Olive Grove Bakery',
        failure: AppException('SI033', detail: '{"reason":"sold_out"}'),
      ),
    );
    expect(find.textContaining('Sold out'), findsOneWidget);
  });

  testWidgets('too many wrong codes shows the wait', (tester) async {
    await _pumpResult(
      tester,
      const PickupAttempt(
        submitted: 'ZZZZZZ',
        restaurantName: 'Olive Grove Bakery',
        failure: AppException('SI035', detail: '{"retry_after_seconds":60}'),
      ),
    );
    expect(find.textContaining('60'), findsOneWidget);
  });

  testWidgets('an unknown QR does not show the token as a typed code', (
    tester,
  ) async {
    await _pumpResult(
      tester,
      const PickupAttempt(
        submitted: _payload,
        restaurantName: 'Olive Grove Bakery',
        failure: AppException('SI030'),
      ),
    );
    expect(find.textContaining('this QR code'), findsOneWidget);
    expect(find.textContaining('aaaaaaaa'), findsNothing);
  });
}

final _home = BusinessHome(
  restaurantName: 'Olive Grove Bakery',
  summary: TodaySummary(
    status: 'active',
    supportEmail: 'contact@arisehub.org',
    date: DateTime.utc(2026, 11, 23),
    windowStart: DateTime.utc(2026, 11, 23, 12),
    windowEnd: DateTime.utc(2026, 11, 23, 15, 30),
    liveListings: 1,
    itemsLeft: 2,
    reserved: 1,
    collected: 0,
  ),
);

class FakePickupGateway implements PickupGateway {
  FakePickupGateway(this.result);

  final Object result;
  final calls = <String>[];

  @override
  Future<PickupCollected> confirm(String code) async {
    calls.add(code);
    final value = result;
    if (value is AppException) {
      throw value;
    }
    return value as PickupCollected;
  }
}

class SeededPickupAttempt extends PickupAttemptController {
  SeededPickupAttempt(this.attempt);

  final PickupAttempt attempt;

  @override
  PickupAttempt? build() => attempt;
}

Future<void> _pump(
  WidgetTester tester, {
  required String location,
  required Widget Function(Widget child) wrap,
}) async {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/business/scan',
        builder: (context, state) => const ScanScreen(),
      ),
      GoRoute(
        path: '/business/scan/code',
        builder: (context, state) => const EnterCodeScreen(),
      ),
      GoRoute(
        path: '/business/scan/result',
        builder: (context, state) => const PickupResultScreen(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    wrap(
      MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpResult(WidgetTester tester, PickupAttempt attempt) {
  return _pump(
    tester,
    location: '/business/scan/result',
    wrap: (child) => ProviderScope(
      overrides: [
        pickupAttemptProvider.overrideWith(() => SeededPickupAttempt(attempt)),
      ],
      child: child,
    ),
  );
}
