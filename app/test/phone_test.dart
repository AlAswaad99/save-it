import 'package:flutter_test/flutter_test.dart';
import 'package:save_it/features/profile/domain/account_profile.dart';

void main() {
  test('a number with a country code stays that country', () {
    expect(e164Phone('+44 7911 123456'), '+447911123456');
    expect(e164Phone('00447911123456'), '+447911123456');
    expect(e164Phone('+1 202 555 0123'), '+12025550123');
  });

  test('a short local number is a UAE number', () {
    expect(e164Phone('501234567'), '+971501234567');
    expect(e164Phone('971501234567'), '+971501234567');
    expect(e164Phone('0501234567'), '+971501234567');
  });

  test('a longer number keeps the country code in the digits', () {
    expect(e164Phone('251944194561'), '+251944194561');
    expect(e164Phone('447911123456'), '+447911123456');
  });

  test('too short a number is rejected', () {
    expect(e164Phone('+44123'), isNull);
    expect(e164Phone(''), isNull);
  });
}
