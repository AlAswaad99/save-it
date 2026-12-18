import 'package:save_it/features/basket/data/basket_store.dart';
import 'package:save_it/features/basket/domain/basket.dart';

class MemoryBasketStore implements BasketStore {
  Basket basket = const Basket.empty();

  @override
  Future<Basket> read() async => basket;

  @override
  Future<void> write(Basket basket) async {
    this.basket = basket;
  }
}
