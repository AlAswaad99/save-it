import 'package:save_it/features/profile/data/external_links.dart';

class MemoryExternalLinks implements ExternalLinks {
  String? mailed;
  double? latitude;
  double? longitude;

  @override
  Future<bool> openMail(String email) async {
    mailed = email;
    return true;
  }

  @override
  Future<bool> openDirections({
    required double latitude,
    required double longitude,
  }) async {
    this.latitude = latitude;
    this.longitude = longitude;
    return true;
  }
}
