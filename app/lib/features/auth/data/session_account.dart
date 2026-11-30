import 'package:save_it/core/session/app_session.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads the role and the two flags the router needs from the signed-in user.
Future<AppSession> loadAppSession(SupabaseClient client) async {
  final user = client.auth.currentUser;
  if (user == null) {
    return const AppSession.guest();
  }
  var row = await _profileRow(client, user.id);
  // The profile trigger commits with the user. A read in the same moment
  // as the auth event can still miss it, and a missing row must not look
  // like a guest or the router sends them back to the email screen.
  if (row == null) {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    row = await _profileRow(client, user.id);
  }
  if (row == null) {
    return const AppSession.customer(profileComplete: false);
  }
  if (row['role'] == 'restaurant') {
    final restaurant = await client
        .from('restaurants')
        .select('terms_accepted_at')
        .eq('user_id', user.id)
        .maybeSingle();
    return AppSession.restaurant(
      restaurantTermsAccepted: restaurant?['terms_accepted_at'] != null,
    );
  }
  final complete =
      row['full_name'] != null &&
      row['phone'] != null &&
      row['terms_accepted_at'] != null;
  return AppSession.customer(profileComplete: complete);
}

Future<Map<String, dynamic>?> _profileRow(
  SupabaseClient client,
  String userId,
) {
  return client
      .from('profiles')
      .select('role, full_name, phone, terms_accepted_at')
      .eq('id', userId)
      .maybeSingle();
}
