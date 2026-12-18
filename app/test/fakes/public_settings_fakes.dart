import 'package:save_it/features/auth/data/public_settings.dart';

class FixedPublicSettings implements PublicSettings {
  const FixedPublicSettings(this.email);

  final String email;

  @override
  Future<String> supportEmail() async => email;
}
