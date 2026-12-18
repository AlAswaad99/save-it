import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/business/pickup_window/data/supabase_pickup_window_repository.dart';
import 'package:save_it/features/business/pickup_window/domain/pickup_window_repository.dart';

final pickupWindowProvider = FutureProvider.autoDispose<PickupWindowDraft>(
  (ref) => ref.watch(pickupWindowRepositoryProvider).load(),
);
