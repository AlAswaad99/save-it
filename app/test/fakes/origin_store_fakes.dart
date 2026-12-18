import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/search_origin.dart';

class MemoryOriginStore implements OriginStore {
  SearchOrigin? origin;

  @override
  Future<SearchOrigin?> read() async => origin;

  @override
  Future<void> write(SearchOrigin origin) async {
    this.origin = origin;
  }
}
