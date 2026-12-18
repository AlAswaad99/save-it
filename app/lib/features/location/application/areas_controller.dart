import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/models/core_models.dart';
import 'package:save_it/features/location/data/supabase_areas_repository.dart';

class SearchOriginAreas extends AsyncNotifier<List<Area>> {
  @override
  Future<List<Area>> build() => ref.watch(areasRepositoryProvider).list();
}

final areasProvider = AsyncNotifierProvider<SearchOriginAreas, List<Area>>(
  SearchOriginAreas.new,
);
