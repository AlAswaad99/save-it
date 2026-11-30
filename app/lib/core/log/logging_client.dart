import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart';
import 'package:save_it/core/log/file_log.dart';

/// Writes every HTTP call to [FileLog]: method, URL, headers, and body.
class LoggingClient extends BaseClient {
  LoggingClient([Client? inner]) : _inner = inner ?? Client();

  final Client _inner;

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    final bytes = await request.finalize().toBytes();
    final started = DateTime.now();
    FileLog.record(
      'http --> ${request.method} ${request.url}\n'
      'headers: ${request.headers}\n'
      'body: ${_bodyText(request.headers, bytes)}',
    );
    final replay = Request(request.method, request.url)
      ..followRedirects = request.followRedirects
      ..maxRedirects = request.maxRedirects
      ..persistentConnection = request.persistentConnection
      ..headers.addAll(request.headers)
      ..bodyBytes = bytes;
    try {
      final response = await _inner.send(replay);
      final responseBytes = await response.stream.toBytes();
      final elapsed = DateTime.now().difference(started).inMilliseconds;
      FileLog.record(
        'http <-- ${response.statusCode} ${request.method} ${request.url} '
        '${elapsed}ms\n'
        'headers: ${response.headers}\n'
        'body: ${_bodyText(response.headers, responseBytes)}',
      );
      return StreamedResponse(
        Stream<List<int>>.value(responseBytes),
        response.statusCode,
        contentLength: responseBytes.length,
        request: replay,
        headers: response.headers,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
        reasonPhrase: response.reasonPhrase,
      );
    } catch (error) {
      final elapsed = DateTime.now().difference(started).inMilliseconds;
      FileLog.record(
        'http xx ${request.method} ${request.url} ${elapsed}ms $error',
      );
      rethrow;
    }
  }

  @override
  void close() => _inner.close();
}

const _bodyCap = 100000;

String _bodyText(Map<String, String> headers, Uint8List bytes) {
  if (bytes.isEmpty) {
    return '';
  }
  final type = _contentType(headers);
  if (_isBinary(type)) {
    return '[binary ${bytes.length} bytes $type]';
  }
  final text = utf8.decode(bytes, allowMalformed: true);
  if (text.length <= _bodyCap) {
    return text;
  }
  return '${text.substring(0, _bodyCap)}\n[truncated ${text.length} chars]';
}

String _contentType(Map<String, String> headers) {
  for (final entry in headers.entries) {
    if (entry.key.toLowerCase() == 'content-type') {
      return entry.value.toLowerCase();
    }
  }
  return '';
}

bool _isBinary(String type) {
  return type.startsWith('image/') ||
      type.startsWith('audio/') ||
      type.startsWith('video/') ||
      type.startsWith('multipart/') ||
      type.contains('octet-stream');
}
