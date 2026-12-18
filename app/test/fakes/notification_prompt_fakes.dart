import 'package:save_it/features/orders/data/notification_prompt.dart';

class MemoryNotificationPrompt implements NotificationPromptStore {
  bool seen = false;

  @override
  Future<bool> hasSeen() async => seen;

  @override
  Future<void> markSeen() async {
    seen = true;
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

class FixedAccountId implements AccountId {
  const FixedAccountId(this.userId);

  @override
  final String? userId;
}
