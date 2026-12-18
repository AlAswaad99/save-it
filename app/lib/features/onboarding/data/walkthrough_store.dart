import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether this install has already passed the walkthrough.
abstract class WalkthroughStore {
  Future<bool> readSeen();

  Future<void> writeSeen();
}

class PreferencesWalkthroughStore implements WalkthroughStore {
  static const seenKey = 'walkthrough_seen';

  @override
  Future<bool> readSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(seenKey) ?? false;
  }

  @override
  Future<void> writeSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(seenKey, true);
  }
}

/// In-memory stand-in for widget tests.

final walkthroughStoreProvider = Provider<WalkthroughStore>(
  (ref) => PreferencesWalkthroughStore(),
);
