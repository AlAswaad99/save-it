import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/log/file_log.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/auth/data/session_account.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthFailureKind { wrongOrExpired, rateLimited, emailAlreadyRegistered }

/// A new email's code is a signup OTP. A returning email's code is a
/// sign-in OTP. The server looks the token up by type, so the wrong type
/// does not consume it.
const emailOtpTypes = <OtpType>[
  OtpType.email,
  OtpType.signup,
  OtpType.magiclink,
];

bool isWrongOtpAttempt({String? code, required String message}) {
  final text = message.toLowerCase();
  return code == 'otp_expired' ||
      text.contains('expired') ||
      text.contains('invalid');
}

bool isExistingEmailAuth({String? code, required String message}) {
  final text = message.toLowerCase();
  return code == 'email_exists' ||
      text.contains('already been registered') ||
      text.contains('already registered') ||
      text.contains('already exists');
}

class AuthFailure implements Exception {
  const AuthFailure(this.kind, {this.retryAfterMinutes});

  final AuthFailureKind kind;
  final int? retryAfterMinutes;
}

class VerifiedEmail {
  const VerifiedEmail({
    required this.role,
    required this.profileComplete,
    required this.email,
    this.restaurantTermsAccepted = false,
  });

  final AppRole role;
  final bool profileComplete;
  final bool restaurantTermsAccepted;
  final String email;
}

abstract class EmailAuth {
  Future<void> sendCode(String email, {bool allowCreate = true});

  Future<VerifiedEmail> verifyCode({required String email, required String code});
}

class SupabaseEmailAuth implements EmailAuth {
  SupabaseEmailAuth(this._ref);

  final Ref _ref;

  @override
  Future<void> sendCode(String email, {bool allowCreate = true}) async {
    final client = _client();
    FileLog.record('auth send allowCreate=$allowCreate email=$email');
    try {
      await client.auth.signInWithOtp(
        email: email,
        shouldCreateUser: allowCreate,
      );
      FileLog.record('auth send ok');
    } on AuthException catch (error) {
      FileLog.record('auth send failed ${_describeAuth(error)}');
      if (allowCreate &&
          isExistingEmailAuth(code: error.code, message: error.message)) {
        await _sendToExisting(client, email);
        return;
      }
      throw _failure(error.message);
    }
  }

  Future<void> _sendToExisting(SupabaseClient client, String email) async {
    try {
      await client.auth.signInWithOtp(email: email, shouldCreateUser: false);
      FileLog.record('auth send ok existing user');
      return;
    } on AuthException catch (error) {
      FileLog.record('auth send existing failed ${_describeAuth(error)}');
    }
    try {
      await client.auth.resend(email: email, type: OtpType.signup);
      FileLog.record('auth resend signup ok');
    } on AuthException catch (error) {
      FileLog.record('auth resend failed ${_describeAuth(error)}');
      throw const AuthFailure(AuthFailureKind.emailAlreadyRegistered);
    }
  }

  @override
  Future<VerifiedEmail> verifyCode({
    required String email,
    required String code,
  }) async {
    final client = _client();
    AuthException? last;
    for (final type in emailOtpTypes) {
      try {
        await client.auth.verifyOTP(email: email, token: code, type: type);
        FileLog.record('auth verify ok type=${type.name}');
        last = null;
        break;
      } on AuthException catch (error) {
        last = error;
        FileLog.record(
          'auth verify failed type=${type.name} ${_describeAuth(error)}',
        );
        if (!isWrongOtpAttempt(code: error.code, message: error.message)) {
          break;
        }
      }
    }
    final failure = last;
    if (failure != null) {
      throw _failure(failure.message);
    }
    final user = client.auth.currentUser;
    if (user == null) {
      throw const AuthFailure(AuthFailureKind.wrongOrExpired);
    }
    final session = await loadAppSession(client);
    final verified = VerifiedEmail(
      role: session.role == AppRole.guest ? AppRole.customer : session.role,
      profileComplete: session.profileComplete,
      restaurantTermsAccepted: session.restaurantTermsAccepted,
      email: user.email ?? email,
    );
    FileLog.record(
      'auth verified role=${verified.role.name} '
      'profile=${verified.profileComplete}',
    );
    return verified;
  }

  SupabaseClient _client() {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return client;
  }

  AuthFailure _failure(String message) {
    if (message.contains('SI050')) {
      return const AuthFailure(
        AuthFailureKind.rateLimited,
        retryAfterMinutes: 60,
      );
    }
    if (isExistingEmailAuth(message: message)) {
      return const AuthFailure(AuthFailureKind.emailAlreadyRegistered);
    }
    return const AuthFailure(AuthFailureKind.wrongOrExpired);
  }
}

String _describeAuth(AuthException error) {
  return 'code=${error.code ?? '-'} status=${error.statusCode ?? '-'} '
      'message=${error.message}';
}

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

final emailAuthProvider = Provider<EmailAuth>(SupabaseEmailAuth.new);

class PendingSignInEmail extends Notifier<String> {
  @override
  String build() => '';

  void setEmail(String email) => state = email;
}

final pendingSignInEmailProvider =
    NotifierProvider<PendingSignInEmail, String>(PendingSignInEmail.new);

String maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 1) {
    return email;
  }
  return '${email.substring(0, 1)}***${email.substring(at)}';
}
