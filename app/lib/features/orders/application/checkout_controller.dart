import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/orders/data/notification_prompt.dart';
import 'package:save_it/features/basket/application/basket_checkout_provider.dart';
import 'package:save_it/features/basket/application/basket_controller.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/orders/application/orders_controller.dart';
import 'package:save_it/features/orders/application/pickup_pass_mapper.dart';
import 'package:save_it/features/orders/application/reservation_state.dart';
import 'package:save_it/features/orders/application/reserve_controller.dart';
import 'package:save_it/features/orders/domain/reservation.dart';

final checkoutControllerProvider = NotifierProvider<CheckoutController, bool>(
  CheckoutController.new,
);

class CheckoutController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<ReserveOutcome> confirm(Basket basket) async {
    if (state) return const ReserveRejected('SI001');
    state = true;
    try {
      final session = ref.read(accountIdProvider).userId;
      final loaded = ref.read(basketCheckoutProvider).asData?.value;
      final result = await ref
          .read(reserveControllerProvider)
          .submit(restaurantId: basket.restaurantId!, lines: basket.lines);
      if (!ref.mounted || ref.read(accountIdProvider).userId != session) {
        return const ReserveRejected('SI001');
      }
      if (result case ReserveSuccess(:final reservation)) {
        ref.read(stockIssueProvider.notifier).clear();
        final passes = ref.read(pickupPassesProvider.notifier);
        final cart = ref.read(basketProvider.notifier);
        await Future.wait([
          if (loaded != null)
            passes.remember(
              pickupPassFromBasket(
                reservation: reservation,
                basket: basket,
                checkout: loaded,
              ),
            ),
          cart.completeCheckout(basket),
        ]);
        if (ref.mounted) ref.invalidate(customerOrdersProvider);
      }
      return result;
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
