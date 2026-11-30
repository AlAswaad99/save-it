class AccountProfile {
  const AccountProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.supportEmail,
  });

  final String fullName;
  final String email;
  final String phone;
  final String supportEmail;

  AccountProfile copyWith({String? fullName, String? phone}) {
    return AccountProfile(
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      supportEmail: supportEmail,
    );
  }
}

final e164Pattern = RegExp(r'^\+[1-9][0-9]{6,14}$');

/// Turns a typed number into E.164.
///
/// A leading `+` or `00` keeps the country code the person typed. Digits with
/// no country code are treated as a UAE mobile, which is the customer market.
String? e164Phone(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final digits = trimmed.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) {
    return null;
  }
  final String phone;
  if (trimmed.startsWith('+')) {
    phone = '+$digits';
  } else if (trimmed.startsWith('00')) {
    phone = '+${digits.substring(2)}';
  } else if (digits.startsWith('971')) {
    phone = '+$digits';
  } else {
    final national = digits.startsWith('0') ? digits.substring(1) : digits;
    phone = '+971$national';
  }
  if (!e164Pattern.hasMatch(phone)) {
    return null;
  }
  return phone;
}

/// `+971501234567` shown as `+971 50 123 4567`.
String formatPhone(String phone) {
  if (!phone.startsWith('+971') || phone.length != 13) {
    return phone;
  }
  final national = phone.substring(4);
  return '+971 ${national.substring(0, 2)} ${national.substring(2, 5)} ${national.substring(5)}';
}

String initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) {
    return '';
  }
  if (parts.length == 1) {
    return parts.first.substring(0, 1).toUpperCase();
  }
  return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
      .toUpperCase();
}
