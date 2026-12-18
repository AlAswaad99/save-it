import 'package:save_it/features/business/listings/domain/yesterday_copy.dart';

abstract class RepeatYesterdayRepository {
  Future<List<YesterdayCopy>> copy();

  Future<void> publishAll(List<String> listingIds);
}
