import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/orders/domain/reservation.dart';

abstract class ReserveGateway {
  Future<Reservation> reserve({
    required String restaurantId,
    required List<BasketLine> lines,
  });
}

class SupabaseReserveGateway implements ReserveGateway {
  SupabaseReserveGateway(this._ref);

  final Ref _ref;

  @override
  Future<Reservation> reserve({
    required String restaurantId,
    required List<BasketLine> lines,
  }) async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return callRpc<Reservation>(
      client,
      'reserve_order',
      params: {
        'restaurant_id': restaurantId,
        'items': [
          for (final line in lines)
            {'listing_id': line.listingId, 'quantity': line.qty},
        ],
      },
      decode: (json) =>
          Reservation.fromJson(Map<String, dynamic>.from(json as Map)),
    );
  }
}

final reserveGatewayProvider = Provider<ReserveGateway>(
  SupabaseReserveGateway.new,
);

/// Calls `reserve_order` and turns the stable error codes into outcomes.
class ReserveController {
  const ReserveController(this._gateway);

  final ReserveGateway _gateway;

  Future<ReserveOutcome> submit({
    required String restaurantId,
    required List<BasketLine> lines,
  }) async {
    try {
      final reservation = await _gateway.reserve(
        restaurantId: restaurantId,
        lines: lines,
      );
      return ReserveSuccess(reservation);
    } on AppException catch (error) {
      return outcomeFromException(error);
    }
  }
}

final reserveControllerProvider = Provider<ReserveController>(
  (ref) => ReserveController(ref.watch(reserveGatewayProvider)),
);
