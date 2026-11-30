import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'env.g.dart';

/// Values from `--dart-define-from-file=env/{dev,prod}.json`.
class Env {
  const Env({
    required this.flavor,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    this.fileLog = '',
  });

  final String flavor;
  final String supabaseUrl;
  final String supabaseAnonKey;

  /// `FILE_LOG` from the env file: `true`, `false`, or empty.
  ///
  /// Empty means on for the dev flavor and off for prod.
  final String fileLog;

  bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  bool get isDev => flavor == 'dev';

  bool get fileLogEnabled => fileLogEnabledFor(flavor: flavor, fileLog: fileLog);

  static const Env fromDefines = Env(
    flavor: String.fromEnvironment('FLAVOR', defaultValue: 'dev'),
    supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
    supabaseAnonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
    fileLog: String.fromEnvironment('FILE_LOG'),
  );
}

/// [fileLog] is the `FILE_LOG` define. An empty value follows the flavor.
bool fileLogEnabledFor({required String flavor, required String fileLog}) {
  switch (fileLog) {
    case 'true':
      return true;
    case 'false':
      return false;
    default:
      return flavor == 'dev';
  }
}

@Riverpod(keepAlive: true)
Env env(Ref ref) => Env.fromDefines;
