import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class NotificationPromptStore {
  Future<bool> hasSeen();

  Future<void> markSeen();
}

class PreferencesNotificationPrompt implements NotificationPromptStore {
  static const key = 'notification_prompt_seen';

  @override
  Future<bool> hasSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? false;
  }

  @override
  Future<void> markSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, true);
  }
}

class MemoryNotificationPrompt implements NotificationPromptStore {
  bool seen = false;

  @override
  Future<bool> hasSeen() async => seen;

  @override
  Future<void> markSeen() async {
    seen = true;
  }
}

final notificationPromptStoreProvider = Provider<NotificationPromptStore>(
  (ref) => PreferencesNotificationPrompt(),
);

abstract class PushClient {
  Future<bool> requestPermission();

  Future<String?> token();
}

class FirebasePushClient implements PushClient {
  @override
  Future<bool> requestPermission() async {
    final settings = await FirebaseMessaging.instance.requestPermission();
    final status = settings.authorizationStatus;
    return status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> token() async {
    final messaging = FirebaseMessaging.instance;
    final registered = messaging.onRegistered.first;
    await messaging.register();
    return registered;
  }
}

final pushClientProvider = Provider<PushClient>((ref) => FirebasePushClient());

String pushPlatform() {
  return switch (defaultTargetPlatform) {
    TargetPlatform.iOS => 'ios',
    TargetPlatform.android => 'android',
    _ => defaultTargetPlatform.name,
  };
}

abstract class DeviceTokenStore {
  Future<void> save({
    required String userId,
    required String token,
    required String platform,
  });
}

class SupabaseDeviceTokenStore implements DeviceTokenStore {
  SupabaseDeviceTokenStore(this._ref);

  final Ref _ref;

  @override
  Future<void> save({
    required String userId,
    required String token,
    required String platform,
  }) async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    await client.from('device_tokens').upsert({
      'user_id': userId,
      'token': token,
      'platform': platform,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'token');
  }
}

class MemoryDeviceTokenStore implements DeviceTokenStore {
  String? userId;
  String? token;
  String? platform;

  @override
  Future<void> save({
    required String userId,
    required String token,
    required String platform,
  }) async {
    this.userId = userId;
    this.token = token;
    this.platform = platform;
  }
}

final deviceTokenStoreProvider = Provider<DeviceTokenStore>(
  SupabaseDeviceTokenStore.new,
);

abstract class AccountId {
  String? get userId;
}

class SupabaseAccountId implements AccountId {
  SupabaseAccountId(this._ref);

  final Ref _ref;

  @override
  String? get userId => _ref.read(supabaseClientProvider)?.auth.currentUser?.id;
}

class FixedAccountId implements AccountId {
  const FixedAccountId(this.userId);

  @override
  final String? userId;
}

final accountIdProvider = Provider<AccountId>(SupabaseAccountId.new);
