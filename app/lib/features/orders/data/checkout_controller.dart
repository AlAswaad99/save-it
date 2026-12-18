import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/orders/data/orders_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/basket/data/basket_checkout.dart';
import 'package:save_it/features/basket/data/basket_store.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/orders/data/reservation_state.dart';
import 'package:save_it/features/orders/data/reserve_gateway.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/features/orders/domain/reservation.dart';

final checkoutControllerProvider = Provider(CheckoutController.new);

class CheckoutController {
  CheckoutController(this.ref);
  final Ref ref;
  bool _pending = false;

  Future<ReserveOutcome> confirm(Basket basket) async {
    if (_pending) return const ReserveRejected('SI001');
    _pending = true;
    try {
      final session = ref.read(supabaseClientProvider)?.auth.currentUser?.id;
      final loaded = ref.read(basketCheckoutProvider).asData?.value;
      final result = await ref
          .read(reserveControllerProvider)
          .submit(restaurantId: basket.restaurantId!, lines: basket.lines);
      if (!ref.mounted ||
          ref.read(supabaseClientProvider)?.auth.currentUser?.id != session) {
        return const ReserveRejected('SI001');
      }
      if (result case ReserveSuccess(:final reservation)) {
        ref.read(stockIssueProvider.notifier).clear();
        final passes = ref.read(pickupPassesProvider.notifier);
        final cart = ref.read(basketProvider.notifier);
        await Future.wait([
          if (loaded != null)
            passes.remember(
              PickupPass.fromBasket(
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
      _pending = false;
    }
  }
}
