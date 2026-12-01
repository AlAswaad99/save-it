import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

bool isOnline(List<ConnectivityResult> status) {
  return status.any((result) => result != ConnectivityResult.none);
}

abstract class ConnectivitySource {
  Stream<bool> get online;
}

class PluginConnectivity implements ConnectivitySource {
  PluginConnectivity([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Stream<bool> get online async* {
    try {
      yield isOnline(await _connectivity.checkConnectivity());
      await for (final status in _connectivity.onConnectivityChanged) {
        yield isOnline(status);
      }
    } catch (_) {
      yield true;
    }
  }
}

class FixedConnectivity implements ConnectivitySource {
  const FixedConnectivity(this.onlineNow);

  final bool onlineNow;

  @override
  Stream<bool> get online async* {
    yield onlineNow;
  }
}

final connectivitySourceProvider = Provider<ConnectivitySource>(
  (ref) => PluginConnectivity(),
);

final onlineProvider = StreamProvider<bool>((ref) {
  return ref.watch(connectivitySourceProvider).online;
});
