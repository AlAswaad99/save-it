import 'package:save_it/core/models/json_converters.dart';
import 'package:save_it/features/location/data/device_location.dart';

class FakeDeviceLocation implements DeviceLocation {
  FakeDeviceLocation({this.granted = true, this.point});

  bool granted;
  GeoPoint? point;
  var requests = 0;

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<GeoPoint?> currentPosition({required Duration timeout}) async {
    requests += 1;
    return point;
  }
}
