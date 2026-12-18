import 'package:save_it/features/onboarding/data/walkthrough_store.dart';

class MemoryWalkthroughStore implements WalkthroughStore {
  MemoryWalkthroughStore({this.seen = false});

  bool seen;

  @override
  Future<bool> readSeen() async => seen;

  @override
  Future<void> writeSeen() async {
    seen = true;
  }
}
