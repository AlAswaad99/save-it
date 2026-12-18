import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/business/domain/pickup_times.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PickupWindowDraft {
  const PickupWindowDraft({
    required this.date,
    required this.range,
    required this.start,
    required this.end,
  });

  final DateTime date;
  final PickupRange range;
  final ClockTime? start;
  final ClockTime? end;

  factory PickupWindowDraft.fromJson(Map<String, dynamic> json) {
    final opens = ClockTime.parse(json['opens'] as String?);
    final closes = ClockTime.parse(json['closes'] as String?);
    final overnight =
        opens != null && closes != null && closes.asMinutes < opens.asMinutes;
    return PickupWindowDraft(
      date: _calendarDate(json['date'] as String),
      range: PickupRange(
        closed: json['is_closed'] == true,
        overnight: overnight,
        opens: opens,
        closes: closes,
        earliest: ClockTime.parse(json['earliest'] as String)!,
        latest: ClockTime.parse(json['latest'] as String)!,
      ),
      start: ClockTime.parse(json['starts_at'] as String?),
      end: ClockTime.parse(json['ends_at'] as String?),
    );
  }
}

DateTime _calendarDate(String value) {
  final parts = value.split('-');
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

abstract class PickupWindowRepository {
  Future<PickupWindowDraft> load();

  Future<void> save(ClockTime start, ClockTime end);
}

class SupabasePickupWindowRepository implements PickupWindowRepository {
  SupabasePickupWindowRepository(this._ref);

  final Ref _ref;

  @override
  Future<PickupWindowDraft> load() async {
    final client = _client();
    final raw = await callRpc<dynamic>(client, 'pickup_window_context');
    return PickupWindowDraft.fromJson(Map<String, dynamic>.from(raw as Map));
  }

  @override
  Future<void> save(ClockTime start, ClockTime end) async {
    await callRpc<dynamic>(
      _client(),
      'set_pickup_window',
      params: {'starts_at': start.label, 'ends_at': end.label},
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

final pickupWindowRepositoryProvider = Provider<PickupWindowRepository>(
  SupabasePickupWindowRepository.new,
);

final pickupWindowProvider = FutureProvider.autoDispose<PickupWindowDraft>(
  (ref) => ref.watch(pickupWindowRepositoryProvider).load(),
);
