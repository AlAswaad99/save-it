import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/onboarding/data/walkthrough_store.dart';

class WalkthroughSeen extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(walkthroughStoreProvider).readSeen();

  Future<void> markSeen() async {
    await ref.read(walkthroughStoreProvider).writeSeen();
    state = const AsyncData(true);
  }
}

final walkthroughSeenProvider = AsyncNotifierProvider<WalkthroughSeen, bool>(
  WalkthroughSeen.new,
);
