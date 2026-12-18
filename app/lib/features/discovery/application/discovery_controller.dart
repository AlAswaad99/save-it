import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/discovery/data/supabase_discovery_repository.dart';
import 'package:save_it/features/discovery/domain/discovery_filter.dart';
import 'package:save_it/features/discovery/domain/discovery_repository.dart';
import 'package:save_it/features/location/application/search_origin_controller.dart';

class DiscoveryFilterController extends Notifier<DiscoveryFilter> {
  @override
  DiscoveryFilter build() => const DiscoveryFilter();

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void apply(DiscoveryFilter filter) {
    state = filter;
  }

  void clear() {
    state = const DiscoveryFilter();
  }

  void toggleCategory(int id) {
    state = state.categoryId == id
        ? state.copyWith(clearCategory: true)
        : state.copyWith(categoryId: id);
  }
}

final discoveryFilterProvider =
    NotifierProvider<DiscoveryFilterController, DiscoveryFilter>(
      DiscoveryFilterController.new,
    );

class DiscoveryCache extends Notifier<DiscoveryPage?> {
  @override
  DiscoveryPage? build() => null;

  void remember(DiscoveryPage page) => state = page;
}

final discoveryCacheProvider = NotifierProvider<DiscoveryCache, DiscoveryPage?>(
  DiscoveryCache.new,
);

final discoveryProvider = FutureProvider<DiscoveryPage?>((ref) async {
  final origin = await ref.watch(searchOriginProvider.future);
  if (origin == null) {
    return null;
  }
  final filter = ref.watch(discoveryFilterProvider);
  final page = await ref
      .watch(discoveryRepositoryProvider)
      .load(origin: origin, filter: filter);
  ref.read(discoveryCacheProvider.notifier).remember(page);
  return page;
});
