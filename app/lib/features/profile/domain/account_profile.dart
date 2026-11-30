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
/// A leading `+` or `00` keeps the country code the person typed. A 9-digit
/// number, or one that already starts with 971, is a UAE mobile. Any other
/// number is used with the country code in the digits, so `251…` stays Ethiopia.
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
    if (digits.length <= 2) {
      return null;
    }
    phone = '+${digits.substring(2)}';
  } else if (_isUaeNational(digits)) {
    final national = digits.startsWith('971')
        ? digits.substring(3)
        : digits.startsWith('0')
        ? digits.substring(1)
        : digits;
    phone = '+971$national';
  } else if (digits.startsWith('0')) {
    return null;
  } else {
    phone = '+$digits';
  }
  if (!e164Pattern.hasMatch(phone)) {
    return null;
  }
  return phone;
}

bool _isUaeNational(String digits) {
  if (digits.startsWith('971')) {
    return digits.substring(3).length == 9;
  }
  if (digits.startsWith('0')) {
    return digits.length == 10;
  }
  return digits.length == 9;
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
