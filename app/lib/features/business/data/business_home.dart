import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/errors/error_messages.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/business/domain/today_summary.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class BusinessHomeRepository {
  Future<BusinessHome> load();
}

class SupabaseBusinessHomeRepository implements BusinessHomeRepository {
  SupabaseBusinessHomeRepository(this._ref);

  final Ref _ref;

  @override
  Future<BusinessHome> load() async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Not signed in');
    }
    try {
      final nameRow = await client
          .from('restaurants')
          .select('name')
          .eq('user_id', userId)
          .single();
      final raw = await client.rpc<Object?>('today_summary');
      final summary = TodaySummary.fromJson(
        Map<String, dynamic>.from(raw! as Map),
      );
      return BusinessHome(
        restaurantName: nameRow['name'] as String? ?? '',
        summary: summary,
      );
    } on PostgrestException catch (error) {
      throw exceptionFromPostgrest(error);
    }
  }
}

final businessHomeRepositoryProvider = Provider<BusinessHomeRepository>(
  SupabaseBusinessHomeRepository.new,
);

final businessHomeProvider = FutureProvider.autoDispose<BusinessHome>(
  (ref) => ref.watch(businessHomeRepositoryProvider).load(),
);
