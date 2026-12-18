import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class PassCache {
  Future<List<PickupPass>> read();

  Future<void> write(List<PickupPass> passes);
}

class SecurePassCache implements PassCache {
  SecurePassCache(String userId) : key = 'passes.v2.$userId';
  final String key;
  static const storage = FlutterSecureStorage();

  @override
  Future<List<PickupPass>> read() async {
    final prefs = await SharedPreferences.getInstance();
    final legacy = prefs.getString('pass_cache');
    if (legacy != null) {
      // Unscoped tokens stay inaccessible until the server confirms ownership.
      await storage.write(key: _legacyKey, value: legacy);
      await prefs.remove('pass_cache');
    }
    return _decode(await storage.read(key: key));
  }

  static const _legacyKey = 'passes.pending-migration';

  Future<void> clear() async {
    await storage.delete(key: key);
    await storage.delete(key: _legacyKey);
    await (await SharedPreferences.getInstance()).remove('pass_cache');
  }

  Future<Map<String, String?>> verifiedTokens(List<PickupPass> server) async {
    final legacy = _decode(await storage.read(key: _legacyKey));
    return {
      for (final old in legacy)
        if (server.any((p) => p.orderId == old.orderId && p.code == old.code))
          old.orderId: old.pickupToken,
    };
  }

  Future<void> finishMigration() => storage.delete(key: _legacyKey);

  List<PickupPass> _decode(String? raw) {
    if (raw == null) {
      return const [];
    }
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return const [];
    }
    return [
      for (final item in decoded)
        if (item is Map) PickupPass.fromJson(item.cast<String, Object?>()),
    ].where((pass) => pass.isReserved).toList();
  }

  @override
  Future<void> write(List<PickupPass> passes) async {
    final active = [
      for (final pass in passes)
        if (pass.isReserved) pass,
    ];
    if (active.isEmpty) {
      await storage.delete(key: key);
      return;
    }
    await storage.write(
      key: key,
      value: jsonEncode([for (final pass in active) pass.toJson()]),
    );
  }
}

class MemoryPassCache implements PassCache {
  List<PickupPass> passes = const [];

  @override
  Future<List<PickupPass>> read() async => [
    for (final pass in passes)
      if (pass.isReserved) pass,
  ];

  @override
  Future<void> write(List<PickupPass> passes) async {
    this.passes = [
      for (final pass in passes)
        if (pass.isReserved) pass,
    ];
  }
}

final passCacheProvider = Provider<PassCache>((ref) {
  if (ref.watch(appSessionProvider).role != AppRole.customer) {
    return MemoryPassCache();
  }
  final id = ref.watch(supabaseClientProvider)?.auth.currentUser?.id;
  return id == null ? MemoryPassCache() : SecurePassCache(id);
});
