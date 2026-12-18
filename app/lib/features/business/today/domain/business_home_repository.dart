import 'package:save_it/features/business/today/domain/today_summary.dart';

abstract class BusinessHomeRepository {
  Future<BusinessHome> load();
}
