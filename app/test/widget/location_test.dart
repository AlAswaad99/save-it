import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:save_it/core/models/core_models.dart';
import 'package:save_it/core/models/json_converters.dart';
import 'package:save_it/features/location/data/supabase_areas_repository.dart';
import 'package:save_it/features/location/data/device_location.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/areas_repository.dart';
import 'package:save_it/features/location/domain/search_origin.dart';
import 'package:save_it/features/onboarding/data/walkthrough_store.dart';
import 'package:save_it/features/onboarding/presentation/splash_screen.dart';
import 'package:save_it/main.dart';

import '../fakes/device_location_fakes.dart';
import '../fakes/origin_store_fakes.dart';
import '../fakes/walkthrough_store_fakes.dart';

void main() {
  const corniche = Area(
    id: 20,
    name: 'Corniche',
    location: GeoPoint(latitude: 24.47419, longitude: 54.34019),
    sort: 20,
  );

  Future<void> openApp(
    WidgetTester tester, {
    OriginStore? origin,
    DeviceLocation? device,
    AreasRepository? areas,
    Now? clock,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          walkthroughStoreProvider.overrideWithValue(
            MemoryWalkthroughStore(seen: true),
          ),
          if (origin != null) originStoreProvider.overrideWithValue(origin),
          if (device != null) deviceLocationProvider.overrideWithValue(device),
          if (areas != null) areasRepositoryProvider.overrideWithValue(areas),
          if (clock != null) clockProvider.overrideWithValue(clock),
        ],
        child: const SaveItApp(),
      ),
    );
    await tester.pump();
    await tester.pump(SplashScreen.hold);
    await tester.pumpAndSettle();
  }

  testWidgets('denying location opens the area picker', (tester) async {
    await openApp(
      tester,
      origin: MemoryOriginStore(),
      device: FakeDeviceLocation(granted: false),
      areas: _FixedAreas([corniche]),
    );

    await tester.tap(find.text('Allow location'));
    await tester.pumpAndSettle();

    expect(find.text('Choose your area'), findsOneWidget);
    expect(find.text('Corniche'), findsOneWidget);
  });

  testWidgets('a position that does not arrive opens the area picker', (
    tester,
  ) async {
    await openApp(
      tester,
      origin: MemoryOriginStore(),
      device: FakeDeviceLocation(),
    );

    await tester.tap(find.text('Allow location'));
    await tester.pumpAndSettle();

    expect(find.text('Choose your area'), findsOneWidget);
  });

  testWidgets('an allowed position is kept and shown after a restart', (
    tester,
  ) async {
    final store = MemoryOriginStore();
    final device = FakeDeviceLocation(
      point: const GeoPoint(latitude: 24.5, longitude: 54.5),
    );
    await openApp(
      tester,
      origin: store,
      device: device,
      clock: () => DateTime.utc(2026, 11, 23, 12),
    );

    await tester.tap(find.text('Allow location'));
    await tester.pumpAndSettle();

    expect(find.text('Current location'), findsOneWidget);
    expect(find.byKey(const Key('origin-24.5-54.5')), findsOneWidget);
    expect(store.origin?.isGps, isTrue);

    await openApp(tester, origin: store, device: device);

    expect(find.text('See food venues near you.'), findsNothing);
    expect(find.text('Current location'), findsOneWidget);
  });

  testWidgets('choosing an area is kept after a restart', (tester) async {
    final store = MemoryOriginStore();
    await openApp(tester, origin: store, areas: _FixedAreas([corniche]));

    await tester.tap(find.text('Choose area instead'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Corniche'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show restaurants'));
    await tester.pumpAndSettle();

    expect(find.text('Corniche'), findsWidgets);
    expect(store.origin?.areaName, 'Corniche');
    expect(store.origin?.isGps, isFalse);

    await openApp(tester, origin: store);

    expect(find.text('See food venues near you.'), findsNothing);
    expect(find.text('Corniche'), findsWidgets);
  });

  testWidgets('current location replaces a chosen area', (tester) async {
    final store = MemoryOriginStore()
      ..origin = SearchOrigin(
        latitude: corniche.location.latitude,
        longitude: corniche.location.longitude,
        isGps: false,
        fixedAt: DateTime.utc(2026, 11, 23, 12),
        areaId: corniche.id,
        areaName: corniche.name,
      );
    final device = FakeDeviceLocation(
      point: const GeoPoint(latitude: 24.6, longitude: 54.6),
    );
    await openApp(
      tester,
      origin: store,
      device: device,
      areas: _FixedAreas([corniche]),
      clock: () => DateTime.utc(2026, 11, 23, 12),
    );

    await tester.tap(find.byKey(const Key('explore-location')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('current-location')), findsOneWidget);

    await tester.tap(find.text('Current location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show restaurants'));
    await tester.pumpAndSettle();

    expect(store.origin?.isGps, isTrue);
    expect(store.origin?.areaName, isNull);
    expect(find.text('Current location'), findsOneWidget);
  });

  testWidgets('a denied current location stays on the area list', (
    tester,
  ) async {
    final store = MemoryOriginStore()
      ..origin = SearchOrigin(
        latitude: corniche.location.latitude,
        longitude: corniche.location.longitude,
        isGps: false,
        fixedAt: DateTime.utc(2026, 11, 23, 12),
        areaId: corniche.id,
        areaName: corniche.name,
      );
    await openApp(
      tester,
      origin: store,
      device: FakeDeviceLocation(granted: false),
      areas: _FixedAreas([corniche]),
    );

    await tester.tap(find.byKey(const Key('explore-location')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Current location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show restaurants'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('current-location-error')), findsOneWidget);
    expect(find.text('Choose your area'), findsOneWidget);
    expect(store.origin?.isGps, isFalse);
  });

  testWidgets('a GPS origin older than 10 minutes refreshes on resume', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 11, 23, 12);
    final device = FakeDeviceLocation(
      point: const GeoPoint(latitude: 24.6, longitude: 54.6),
    );
    final store = MemoryOriginStore()
      ..origin = SearchOrigin(
        latitude: 24.5,
        longitude: 54.5,
        isGps: true,
        fixedAt: now.subtract(const Duration(minutes: 11)),
      );

    await openApp(tester, origin: store, device: device, clock: () => now);

    expect(device.requests, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(device.requests, 1);
    expect(find.byKey(const Key('origin-24.6-54.6')), findsOneWidget);
  });
}

class _FixedAreas implements AreasRepository {
  _FixedAreas(this.areas);

  final List<Area> areas;

  @override
  Future<List<Area>> list() async => areas;
}
