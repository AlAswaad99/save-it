import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/orders/data/reserve_gateway.dart';
import 'package:save_it/features/orders/domain/reservation.dart';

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
