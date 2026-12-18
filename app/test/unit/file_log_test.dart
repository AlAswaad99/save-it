import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:save_it/core/config/env.dart';
import 'package:save_it/core/log/file_log.dart';
import 'package:save_it/core/log/logging_client.dart';
import 'package:save_it/core/log/shake_log.dart';
import 'package:save_it/features/auth/data/email_auth.dart';

void main() {
  test('file log follows the flavor unless FILE_LOG is set', () {
    expect(fileLogEnabledFor(flavor: 'dev', fileLog: ''), isTrue);
    expect(fileLogEnabledFor(flavor: 'prod', fileLog: ''), isFalse);
    expect(fileLogEnabledFor(flavor: 'prod', fileLog: 'true'), isTrue);
    expect(fileLogEnabledFor(flavor: 'dev', fileLog: 'false'), isFalse);
  });

  test('two sharp movements export once, then wait', () {
    final gate = ShakeGate();
    final start = DateTime.utc(2026, 11, 30, 18);
    expect(gate.sample(20, 0, 0, start), isFalse);
    expect(
      gate.sample(20, 0, 0, start.add(const Duration(milliseconds: 250))),
      isTrue,
    );
    expect(
      gate.sample(20, 0, 0, start.add(const Duration(milliseconds: 500))),
      isFalse,
    );
    expect(
      gate.sample(1, 0, 0, start.add(const Duration(seconds: 4))),
      isFalse,
    );
  });

  test('an existing-email auth error is recognised', () {
    expect(
      isExistingEmailAuth(
        code: 'email_exists',
        message: 'A user with this email address has already been registered',
      ),
      isTrue,
    );
    expect(
      isExistingEmailAuth(message: 'Token has expired or is invalid'),
      isFalse,
    );
  });

  test('an export name carries the timestamp', () {
    expect(
      exportLogFileName(DateTime.utc(2026, 12, 1, 11, 40, 17, 353, 850)),
      'save-it-2026-12-01T11-40-17.353850Z.log',
    );
  });

  test('the log file keeps the newest lines', () async {
    final file = File(
      '${Directory.systemTemp.path}/save-it-log-test-${DateTime.now().microsecondsSinceEpoch}.log',
    );
    final log = FileLog(file, maxBytes: 70);
    log.write('first ${'x' * 400}');
    log.write('ENDMARKER');
    await log.flush();

    final text = file.readAsStringSync();
    expect(text, contains('ENDMARKER'));
    expect(text, isNot(contains('xxx')));
    expect(text.length, lessThanOrEqualTo(70));
    await file.delete();
  });

  test('an http call records the url, headers, and both bodies', () async {
    final file = File(
      '${Directory.systemTemp.path}/save-it-http-test-${DateTime.now().microsecondsSinceEpoch}.log',
    );
    FileLog.active = FileLog(file, maxBytes: 2000000);
    addTearDown(() {
      FileLog.active = null;
      if (file.existsSync()) {
        file.deleteSync();
      }
    });
    final client = LoggingClient(
      MockClient((request) async {
        return http.Response(
          '{"ok":true}',
          201,
          headers: {'content-type': 'application/json', 'x-trace': 'abc'},
        );
      }),
    );
    final response = await client.post(
      Uri.parse('https://example.test/auth/v1/verify'),
      headers: {'apikey': 'anon', 'content-type': 'application/json'},
      body: '{"token":"123456","type":"email"}',
    );

    expect(response.statusCode, 201);
    expect(response.body, '{"ok":true}');
    await FileLog.active!.flush();
    final text = file.readAsStringSync();
    expect(text, contains('POST https://example.test/auth/v1/verify'));
    expect(text, contains('apikey: anon'));
    expect(text, contains('{"token":"123456","type":"email"}'));
    expect(text, contains('201 POST'));
    expect(text, contains('x-trace: abc'));
    expect(text, contains('{"ok":true}'));
  });
}
