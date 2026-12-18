import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/basket/application/basket_controller.dart';
import 'package:save_it/features/basket/data/basket_checkout.dart';
import 'package:save_it/features/basket/domain/basket_checkout.dart';

final basketCheckoutProvider = FutureProvider<BasketCheckout?>((ref) async {
  final basket = await ref.watch(basketProvider.future);
  if (basket.isEmpty) {
    return null;
  }
  return ref.watch(basketCheckoutSourceProvider).load(basket);
});
