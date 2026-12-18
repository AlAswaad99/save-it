import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Append-only log on the device. Started only when [Env.fileLogEnabled].
///
/// The file stays on the phone until the user exports it from Profile.
/// A turned-on log includes request URLs, headers, and bodies.
class FileLog {
  FileLog(this.file, {this.maxBytes = 2000000});

  static FileLog? active;

  final File file;
  final int maxBytes;
  Future<void> _writes = Future<void>.value();

  static Future<void> start() async {
    final directory = await getApplicationDocumentsDirectory();
    final log = FileLog(File('${directory.path}/save-it.log'));
    active = log;
    log.write('log start');
  }

  static void record(String message) {
    active?.write(message);
  }

  void write(String message) {
    final line = '${DateTime.now().toUtc().toIso8601String()} $message';
    debugPrint('save-it: $line');
    _writes = _writes.then((_) async {
      try {
        await _append(line);
      } catch (error) {
        debugPrint('save-it log failed: $error');
      }
    });
  }

  Future<void> flush() => _writes;

  Future<void> _append(String line) async {
    await file.writeAsString('$line\n', mode: FileMode.append, flush: true);
    final length = await file.length();
    if (length <= maxBytes) {
      return;
    }
    final text = await file.readAsString();
    final kept = text.substring(text.length - (maxBytes ~/ 2));
    final newline = kept.indexOf('\n');
    final trimmed = newline == -1 || newline == kept.length - 1
        ? kept
        : kept.substring(newline + 1);
    await file.writeAsString(trimmed, flush: true);
  }
}

class FileLogRouteObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _log('push', route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _log('pop', route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _log('replace', newRoute, oldRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _log('remove', route, previousRoute);
  }

  @override
  void didStartUserGesture(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    _log('gesture-start', route, previousRoute);
  }

  @override
  void didStopUserGesture() {
    FileLog.record('nav gesture-stop');
  }

  void _log(String action, Route<dynamic>? route, Route<dynamic>? previous) {
    FileLog.record(
      'nav $action ${_describeRoute(route)} previous=${_describeRoute(previous)}',
    );
  }

  String _describeRoute(Route<dynamic>? route) {
    if (route == null) {
      return '-';
    }
    final settings = route.settings;
    return '${route.runtimeType} name=${settings.name} '
        'arguments=${settings.arguments} current=${route.isCurrent} '
        'active=${route.isActive}';
  }
}

/// Writes every provider add, update, failure, and disposal.
final class FileLogProviderObserver extends ProviderObserver {
  const FileLogProviderObserver();

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    FileLog.record(
      'state add ${context.provider} mutation=${context.mutation} '
      'value=${_stateText(value)}',
    );
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    FileLog.record(
      'state update ${context.provider} mutation=${context.mutation}\n'
      'previous=${_stateText(previousValue)}\n'
      'next=${_stateText(newValue)}',
    );
  }

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    FileLog.record(
      'state fail ${context.provider} mutation=${context.mutation}\n'
      '$error\n$stackTrace',
    );
  }

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    FileLog.record(
      'state dispose ${context.provider} mutation=${context.mutation}',
    );
  }

  @override
  void didUnmountProvider(ProviderObserverContext context) {
    FileLog.record('state unmount ${context.provider}');
  }
}

String describeGoRouterState(GoRouterState state) {
  return 'uri=${state.uri} matched=${state.matchedLocation} '
      'path=${state.path} fullPath=${state.fullPath} name=${state.name} '
      'pathParameters=${state.pathParameters} '
      'query=${state.uri.queryParameters} fragment=${state.uri.fragment} '
      'extra=${state.extra} error=${state.error} '
      'pageKey=${state.pageKey.value} top=${state.topRoute?.path}';
}

void logRouteMatchList(String reason, RouteMatchList configuration) {
  final matches = configuration.matches
      .map((match) => match.toString())
      .join('\n');
  FileLog.record(
    'route $reason uri=${configuration.uri} fullPath=${configuration.fullPath} '
    'pathParameters=${configuration.pathParameters} '
    'extra=${configuration.extra} error=${configuration.error}\n$matches',
  );
}

String _stateText(Object? value) {
  if (value == null) {
    return 'null';
  }
  try {
    final text = value.toString();
    if (text.length <= 8000) {
      return text;
    }
    return '${text.substring(0, 8000)}…[truncated ${text.length} chars]';
  } catch (error) {
    return '${value.runtimeType} toString failed: $error';
  }
}

/// `save-it-2026-12-01T11-40-17.353850Z.log`. Colons are not used.
String exportLogFileName(DateTime time) {
  final stamp = time.toUtc().toIso8601String().replaceAll(':', '-');
  return 'save-it-$stamp.log';
}

Future<void> shareFileLog() async {
  final log = FileLog.active;
  if (log == null) {
    return;
  }
  await log.flush();
  if (!log.file.existsSync()) {
    return;
  }
  final directory = await getTemporaryDirectory();
  final copy = File('${directory.path}/${exportLogFileName(DateTime.now())}');
  await log.file.copy(copy.path);
  await SharePlus.instance.share(
    ShareParams(files: [XFile(copy.path)], subject: 'Save It log'),
  );
}
