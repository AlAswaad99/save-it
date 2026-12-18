import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/models/core_models.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/location/domain/areas_repository.dart';

class SupabaseAreasRepository implements AreasRepository {
  SupabaseAreasRepository(this._ref);

  final Ref _ref;

  @override
  Future<List<Area>> list() async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    final rows = await client.from('areas').select().order('sort');
    return [
      for (final row in rows)
        Area.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }
}

final areasRepositoryProvider = Provider<AreasRepository>(
  SupabaseAreasRepository.new,
);
