import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/orders/domain/customer_status_repository.dart';

class SupabaseCustomerStatusRepository implements CustomerStatusRepository {
  SupabaseCustomerStatusRepository(this._ref);

  final Ref _ref;

  @override
  Future<CustomerStatus> load() async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return callRpc<CustomerStatus>(
      client,
      'my_status',
      decode: (json) =>
          CustomerStatus.fromJson(Map<String, dynamic>.from(json as Map)),
    );
  }
}

final customerStatusRepositoryProvider = Provider<CustomerStatusRepository>(
  SupabaseCustomerStatusRepository.new,
);
