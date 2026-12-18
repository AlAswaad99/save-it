import 'package:save_it/features/business/orders/domain/restaurant_order.dart';

abstract class RestaurantOrdersRepository {
  Future<List<RestaurantOrder>> load(String? status);
}
