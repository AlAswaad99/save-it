import 'package:save_it/core/network/connectivity.dart';

class FixedConnectivity implements ConnectivitySource {
  const FixedConnectivity(this.onlineNow);

  final bool onlineNow;

  @override
  Stream<bool> get online async* {
    yield onlineNow;
  }
}
