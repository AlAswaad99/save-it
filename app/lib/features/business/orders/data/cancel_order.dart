import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';

abstract class CancelOrderGateway {
  Future<void> cancel({
    required String orderId,
    required String reason,
    String? note,
  });
}

class SupabaseCancelOrderGateway implements CancelOrderGateway {
  SupabaseCancelOrderGateway(this._ref);

  final Ref _ref;

  @override
  Future<void> cancel({
    required String orderId,
    required String reason,
    String? note,
  }) async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    await callRpc<dynamic>(
      client,
      'cancel_order',
      params: {'order_id': orderId, 'reason': reason, 'note': note},
    );
  }
}

final cancelOrderGatewayProvider = Provider<CancelOrderGateway>(
  SupabaseCancelOrderGateway.new,
);
