import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/features/auth/data/email_auth.dart';

class FakeEmailAuth implements EmailAuth {
  FakeEmailAuth({
    this.profileComplete = false,
    this.restaurantTermsAccepted = false,
    this.role = AppRole.customer,
    this.verifyFailure,
    this.sendFailure,
  });

  bool profileComplete;
  bool restaurantTermsAccepted;
  AppRole role;
  AuthFailure? verifyFailure;
  AuthFailure? sendFailure;
  var sends = 0;
  String? lastEmail;
  bool? lastAllowCreate;

  @override
  Future<void> sendCode(String email, {bool allowCreate = true}) async {
    sends += 1;
    lastEmail = email;
    lastAllowCreate = allowCreate;
    final failure = sendFailure;
    if (failure != null) {
      throw failure;
    }
  }

  @override
  Future<VerifiedEmail> verifyCode({
    required String email,
    required String code,
  }) async {
    final failure = verifyFailure;
    if (failure != null) {
      throw failure;
    }
    return VerifiedEmail(
      role: role,
      profileComplete: profileComplete,
      restaurantTermsAccepted: restaurantTermsAccepted,
      email: email,
    );
  }
}
