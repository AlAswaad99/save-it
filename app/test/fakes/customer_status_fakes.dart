import 'dart:async';

import 'package:save_it/features/orders/domain/customer_status_repository.dart';

class FixedCustomerStatusRepository implements CustomerStatusRepository {
  const FixedCustomerStatusRepository(this.status);

  final CustomerStatus status;

  @override
  Future<CustomerStatus> load() async => status;
}
