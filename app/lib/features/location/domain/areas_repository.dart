import 'package:save_it/core/models/core_models.dart';

abstract class AreasRepository {
  Future<List<Area>> list();
}
