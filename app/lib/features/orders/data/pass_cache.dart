import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class PassCache {
  Future<List<PickupPass>> read();

  Future<void> write(List<PickupPass> passes);
}

class PreferencesPassCache implements PassCache {
  static const key = 'pass_cache';

  @override
  Future<List<PickupPass>> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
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
    final prefs = await SharedPreferences.getInstance();
    final active = [
      for (final pass in passes)
        if (pass.isReserved) pass,
    ];
    if (active.isEmpty) {
      await prefs.remove(key);
      return;
    }
    await prefs.setString(
      key,
      jsonEncode([for (final pass in active) pass.toJson()]),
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

final passCacheProvider = Provider<PassCache>((ref) => PreferencesPassCache());
