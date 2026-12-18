import 'package:save_it/features/orders/domain/customer_order.dart';

abstract class OrdersRepository {
  Future<List<CustomerOrder>> load(
    String scope, {
    CustomerOrder? before,
    String? orderId,
  });
}
