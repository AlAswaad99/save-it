import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/location/data/device_location.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/search_origin.dart';

const gpsRefreshAfter = Duration(minutes: 10);

class SearchOriginController extends AsyncNotifier<SearchOrigin?> {
  @override
  Future<SearchOrigin?> build() => ref.watch(originStoreProvider).read();

  Future<void> refreshGpsIfStale() async {
    final origin = state.value;
    if (origin == null || !origin.isGps) {
      return;
    }
    final age = ref.read(clockProvider)().toUtc().difference(origin.fixedAt);
    if (age < gpsRefreshAfter) {
      return;
    }
    final point = await ref
        .read(deviceLocationProvider)
        .currentPosition(timeout: locationTimeout);
    if (point == null || !ref.mounted || state.value != origin) {
      return;
    }
    await save(
      SearchOrigin(
        latitude: point.latitude,
        longitude: point.longitude,
        isGps: true,
        fixedAt: ref.read(clockProvider)().toUtc(),
      ),
    );
  }

  Future<void> save(SearchOrigin origin) async {
    await ref.read(originStoreProvider).write(origin);
    state = AsyncData(origin);
  }
}

final searchOriginProvider =
    AsyncNotifierProvider<SearchOriginController, SearchOrigin?>(
      SearchOriginController.new,
    );
