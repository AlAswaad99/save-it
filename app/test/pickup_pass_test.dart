import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/core/widgets/save_it_logo.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/orders/data/pass_cache.dart';
import 'package:save_it/features/orders/data/reservation_state.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/features/orders/presentation/order_detail_screen.dart';
import 'package:save_it/features/profile/data/external_links.dart';
import 'package:save_it/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the pickup code alphabet never uses 0, O, 1, or I', () {
    expect(orderCodeAlphabet.contains('0'), isFalse);
    expect(orderCodeAlphabet.contains('O'), isFalse);
    expect(orderCodeAlphabet.contains('1'), isFalse);
    expect(orderCodeAlphabet.contains('I'), isFalse);
    expect(isSafeOrderCode('K7Q2MX'), isTrue);
    expect(isSafeOrderCode('K0Q2MX'), isFalse);
    expect(isSafeOrderCode('KOQ2MX'), isFalse);
    expect(isSafeOrderCode('K1Q2MX'), isFalse);
    expect(isSafeOrderCode('KIQ2MX'), isFalse);
    expect(spacedOrderCode('K7Q2MX'), 'K 7 Q 2 M X');
    expect(isPickupToken('00112233445566778899aabbccddeeff'), isTrue);
    expect(isPickupToken('K7Q2MX'), isFalse);
    expect(
      pickupQrPayload('00112233445566778899aabbccddeeff'),
      'saveit:v1:00112233445566778899aabbccddeeff',
    );
  });

  test('a refresh keeps the QR secret the server does not return', () {
    final cached = _samplePass();
    final refreshed = mergePickupToken(
      cached.copyWithPickupToken(null),
      cached.pickupToken,
    );
    expect(refreshed.pickupToken, cached.pickupToken);
    expect(
      mergePickupToken(cached, 'ffffffffffffffffffffffffffffffff').pickupToken,
      cached.pickupToken,
    );
  });

  test('the countdown uses the stored window end', () {
    final end = DateTime.utc(2026, 11, 23, 17, 30);
    final left = windowCountdown(end, DateTime.utc(2026, 11, 23, 16, 10));
    expect(left.closed, isFalse);
    expect(left.hours, 1);
    expect(left.minutes, 20);
    expect(windowCountdown(end, end).closed, isTrue);
  });

  testWidgets('the pass QR is saveit:v1 and directions use the coordinates', (
    tester,
  ) async {
    final links = MemoryExternalLinks();
    final pass = PickupPass(
      orderId: 'order-1',
      code: 'K7Q2MX',
      restaurantName: 'Olive Grove Bakery',
      address: 'Shams Boutik',
      latitude: 24.45,
      longitude: 54.37,
      windowStart: DateTime.utc(2026, 11, 23, 16),
      windowEnd: DateTime.utc(2026, 11, 23, 17, 20),
      items: const [
        PassItem(name: 'Croissant box', quantity: 2, lineTotal: 30),
      ],
      total: 30,
      pricesIncludeVat: true,
      pickupToken: '00112233445566778899aabbccddeeff',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pickupPassesProvider.overrideWith(() => _Passes(pass)),
          externalLinksProvider.overrideWithValue(links),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 23, 16)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const OrderDetailScreen(orderId: 'order-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final qr = tester.widget<PickupQrCode>(find.byType(PickupQrCode));
    expect(qr.payload, 'saveit:v1:00112233445566778899aabbccddeeff');
    final image = tester.widget<QrImageView>(find.byType(QrImageView));
    expect(image.errorCorrectionLevel, QrErrorCorrectLevel.H);
    expect(
      (image.embeddedImage! as AssetImage).assetName,
      SaveItLogo.assetPath,
    );
    expect(find.text('K 7 Q 2 M X'), findsOneWidget);
    expect(find.text('Closes in 1 h 20 min'), findsOneWidget);

    await tester.tap(find.text('Directions'));
    await tester.pump();
    expect(links.latitude, 24.45);
    expect(links.longitude, 54.37);
  });

  test('pass_cache keeps reserved orders only', () async {
    SharedPreferences.setMockInitialValues({});
    final cache = PreferencesPassCache();
    await cache.write([_samplePass(), _samplePass(status: 'collected')]);
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(PreferencesPassCache.key);
    expect(raw, contains('order-1'));
    expect(raw, isNot(contains('collected')));
    final stored = await cache.read();
    expect(stored, hasLength(1));
    expect(stored.single.code, 'K7Q2MX');
    expect(stored.single.pickupToken, '00112233445566778899aabbccddeeff');
  });

  testWidgets('an offline phone still opens the saved pass', (tester) async {
    final cache = MemoryPassCache()..passes = [_samplePass()];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          passCacheProvider.overrideWithValue(cache),
          connectivitySourceProvider.overrideWithValue(
            const FixedConnectivity(false),
          ),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 23, 16)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const OrderDetailScreen(orderId: 'order-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('offline-pass')), findsOneWidget);
    expect(find.text('Offline: showing saved pass'), findsOneWidget);
    expect(find.text('K 7 Q 2 M X'), findsOneWidget);
    expect(find.text('Closes in 1 h 20 min'), findsOneWidget);
  });
}

PickupPass _samplePass({String status = 'reserved'}) {
  return PickupPass(
    orderId: 'order-1',
    code: 'K7Q2MX',
    restaurantName: 'Olive Grove Bakery',
    address: 'Shams Boutik',
    latitude: 24.45,
    longitude: 54.37,
    windowStart: DateTime.utc(2026, 11, 23, 16),
    windowEnd: DateTime.utc(2026, 11, 23, 17, 20),
    items: const [PassItem(name: 'Croissant box', quantity: 2, lineTotal: 30)],
    total: 30,
    pricesIncludeVat: true,
    status: status,
    pickupToken: '00112233445566778899aabbccddeeff',
  );
}

class _Passes extends PickupPassMemory {
  _Passes(this.pass);

  final PickupPass pass;

  @override
  Future<Map<String, PickupPass>> build() async => {pass.orderId: pass};
}
