import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/business/pickup_window/domain/pickup_times.dart';
import 'package:save_it/features/business/pickup_window/domain/pickup_window_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabasePickupWindowRepository implements PickupWindowRepository {
  SupabasePickupWindowRepository(this._ref);

  final Ref _ref;

  @override
  Future<PickupWindowDraft> load() async {
    final client = _client();
    final raw = await callRpc<dynamic>(client, 'pickup_window_context');
    return PickupWindowDraft.fromJson(Map<String, dynamic>.from(raw as Map));
  }

  @override
  Future<void> save(ClockTime start, ClockTime end) async {
    await callRpc<dynamic>(
      _client(),
      'set_pickup_window',
      params: {'starts_at': start.label, 'ends_at': end.label},
    );
  }

  SupabaseClient _client() {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return client;
  }
}

final pickupWindowRepositoryProvider = Provider<PickupWindowRepository>(
  SupabasePickupWindowRepository.new,
);
