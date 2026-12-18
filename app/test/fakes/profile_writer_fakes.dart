import 'package:save_it/features/auth/data/profile_writer.dart';

class FakeProfileWriter implements ProfileWriter {
  String? fullName;
  String? phone;
  var accepted = false;

  @override
  Future<void> complete({
    required String fullName,
    required String phone,
    required bool acceptTerms,
  }) async {
    this.fullName = fullName;
    this.phone = phone;
    accepted = acceptTerms;
  }
}
