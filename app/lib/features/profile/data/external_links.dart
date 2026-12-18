import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

abstract class ExternalLinks {
  Future<bool> openMail(String email);

  Future<bool> openDirections({
    required double latitude,
    required double longitude,
  });
}

class UrlLauncherLinks implements ExternalLinks {
  @override
  Future<bool> openMail(String email) {
    return launchUrl(Uri.parse('mailto:$email'));
  }

  @override
  Future<bool> openDirections({
    required double latitude,
    required double longitude,
  }) {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

final externalLinksProvider = Provider<ExternalLinks>(
  (ref) => UrlLauncherLinks(),
);
