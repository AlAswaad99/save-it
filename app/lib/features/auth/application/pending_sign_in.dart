import 'package:flutter_riverpod/flutter_riverpod.dart';

class PendingSignInEmail extends Notifier<String> {
  @override
  String build() => '';

  void setEmail(String email) => state = email;
}

final pendingSignInEmailProvider = NotifierProvider<PendingSignInEmail, String>(
  PendingSignInEmail.new,
);

String maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 1) {
    return email;
  }
  return '${email.substring(0, 1)}***${email.substring(at)}';
}
