import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';

class RestaurantAccount {
  RestaurantAccount.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      address = json['address'] as String?,
      phone = json['phone'] as String?,
      email = json['login_email'] as String,
      hours = {
        for (final row
            in (json['opening_hours'] as List<dynamic>)
                .cast<Map<String, dynamic>>())
          row['weekday'] as int: row['is_closed'] == true
              ? null
              : (
                  open: (row['opens_at'] as String).substring(0, 5),
                  close: (row['closes_at'] as String).substring(0, 5),
                ),
      };
  final String name;
  final String? address;
  final String? phone;
  final String email;
  // Postgres weekdays start on Sunday. A null entry means closed.
  final Map<int, ({String open, String close})?> hours;
}

final restaurantAccountProvider = FutureProvider.autoDispose<RestaurantAccount>(
  (ref) async {
    final client = ref.watch(supabaseClientProvider);
    final id = client?.auth.currentUser?.id;
    if (client == null || id == null) {
      throw StateError('Missing restaurant session');
    }
    final row = await client
        .from('restaurants')
        .select(
          'name,address,phone,login_email,opening_hours(weekday,is_closed,opens_at,closes_at)',
        )
        .eq('user_id', id)
        .single();
    return RestaurantAccount.fromJson(row);
  },
);
