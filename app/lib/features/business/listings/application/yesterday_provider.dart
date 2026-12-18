import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/business/listings/data/supabase_repeat_yesterday_repository.dart';
import 'package:save_it/features/business/listings/domain/yesterday_copy.dart';

final yesterdayCopiesProvider = FutureProvider.autoDispose<List<YesterdayCopy>>(
  (ref) => ref.watch(repeatYesterdayRepositoryProvider).copy(),
);
