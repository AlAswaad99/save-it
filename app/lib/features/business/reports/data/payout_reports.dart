import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:save_it/core/config/env.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/business/reports/domain/payout_report.dart';
import 'package:share_plus/share_plus.dart';

final payoutReportProvider = FutureProvider.autoDispose
    .family<PayoutReport, String>((ref, month) async {
      final client = ref.watch(supabaseClientProvider);
      if (client == null) throw StateError('Supabase unavailable');
      return callRpc<PayoutReport>(
        client,
        'payout_summary',
        params: {'month': '$month-01'},
        decode: (json) => PayoutReport.fromJson(json as Map<String, dynamic>),
      );
    });

typedef DownloadReport = Future<Uint8List> Function(
  String month,
  ReportFormat format,
);
typedef ShareReport = Future<void> Function(
  Uint8List bytes,
  String month,
  ReportFormat format,
  Rect origin,
);

final downloadReportProvider = Provider<DownloadReport>((ref) {
  final env = ref.watch(envProvider);
  final client = ref.watch(supabaseClientProvider);
  return (month, format) async {
    if (client == null) throw StateError('Supabase unavailable');
    final auth = client.auth;
    final session = auth.currentSession;
    if (session == null) throw StateError('Missing session');
    final current = session.isExpired
        ? (await auth.refreshSession()).session
        : session;
    if (current == null || current.user.id != session.user.id) {
      throw StateError('Session changed');
    }
    // functions_client decodes application/pdf as UTF-8. Preserve both the
    // binary PDF and the CSV byte order mark by reading the response bytes.
    final url = Uri.parse(env.supabaseUrl)
        .resolve('/functions/v1/payout-report')
        .replace(queryParameters: {'month': month, 'format': format.name});
    final response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer ${current.accessToken}',
            'apikey': env.supabaseAnonKey,
          },
        )
        .timeout(const Duration(seconds: 45));
    if (auth.currentUser?.id != current.user.id) {
      throw StateError('Session changed');
    }
    return reportBytes(response, format);
  };
});

Uint8List reportBytes(http.Response response, ReportFormat format) {
  final mime = response.headers['content-type']?.split(';').first.trim();
  if (response.statusCode != 200 ||
      mime != format.mime ||
      response.bodyBytes.isEmpty) {
    throw const FormatException('Invalid payout attachment');
  }
  return response.bodyBytes;
}

final shareReportProvider = Provider<ShareReport>((ref) {
  return (bytes, month, format, origin) async {
    final cache = await getTemporaryDirectory();
    // The receiving app may still need this file after the chooser closes.
    final directory = await cache.createTemp('payout-');
    final file = File('${directory.path}/Save-It-$month.${format.name}');
    await file.writeAsBytes(bytes, flush: true);
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: format.mime)],
        sharePositionOrigin: origin,
      ),
    );
    if (result.status == ShareResultStatus.unavailable) {
      throw StateError('Sharing unavailable');
    }
  };
});
