import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/business/today/data/supabase_business_home_repository.dart';
import 'package:save_it/features/business/today/domain/today_summary.dart';

final businessHomeProvider = FutureProvider.autoDispose<BusinessHome>(
  (ref) => ref.watch(businessHomeRepositoryProvider).load(),
);
