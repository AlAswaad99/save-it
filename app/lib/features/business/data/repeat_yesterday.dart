import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/business/domain/yesterday_copy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class RepeatYesterdayRepository {
  Future<List<YesterdayCopy>> copy();

  Future<void> publishAll(List<String> listingIds);
}

class SupabaseRepeatYesterdayRepository implements RepeatYesterdayRepository {
  SupabaseRepeatYesterdayRepository(this._ref);

  final Ref _ref;

  @override
  Future<List<YesterdayCopy>> copy() async {
    final raw = await callRpc<dynamic>(_client(), 'copy_yesterday_listings');
    final rows = raw is List ? raw : const <dynamic>[];
    return [
      for (final row in rows)
        YesterdayCopy.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  @override
  Future<void> publishAll(List<String> listingIds) async {
    await callRpc<dynamic>(
      _client(),
      'publish_listings',
      params: {'listing_ids': listingIds},
    );
  }

  SupabaseClient _client() {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return client;
  }
}

final repeatYesterdayRepositoryProvider = Provider<RepeatYesterdayRepository>(
  SupabaseRepeatYesterdayRepository.new,
);

final yesterdayCopiesProvider = FutureProvider.autoDispose<List<YesterdayCopy>>(
  (ref) => ref.watch(repeatYesterdayRepositoryProvider).copy(),
);
