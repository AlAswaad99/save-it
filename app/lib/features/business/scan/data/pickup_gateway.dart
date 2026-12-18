import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/business/scan/domain/pickup_confirmation.dart';

abstract class PickupGateway {
  Future<PickupCollected> confirm(String code);
}

class SupabasePickupGateway implements PickupGateway {
  SupabasePickupGateway(this._ref);

  final Ref _ref;

  @override
  Future<PickupCollected> confirm(String code) {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return callRpc<PickupCollected>(
      client,
      'confirm_pickup',
      params: {'code': code},
      decode: decodePickup,
    );
  }
}

final pickupGatewayProvider = Provider<PickupGateway>(
  SupabasePickupGateway.new,
);
