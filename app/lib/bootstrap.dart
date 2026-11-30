import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:save_it/core/config/env.dart';
import 'package:save_it/core/log/file_log.dart';
import 'package:save_it/core/log/logging_client.dart';
import 'package:save_it/firebase_options_dev.dart' as firebase_dev;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Starts bindings, Firebase for the dev flavor, and Supabase when env defines a project.
///
/// Prod has no Firebase app yet. `firebase_options_prod.dart` is added when
/// `flutterfire configure` is run for the prod project.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final env = Env.fromDefines;
  if (env.fileLogEnabled) {
    await FileLog.start();
    WidgetsBinding.instance.addObserver(_FileLogLifecycle());
    FileLog.record('boot flavor=${env.flavor}');
  }
  if (env.isDev) {
    await Firebase.initializeApp(
      options: firebase_dev.DefaultFirebaseOptions.currentPlatform,
    );
    FlutterError.onError = (details) {
      FileLog.record('flutter ${details.exceptionAsString()}');
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      FileLog.record('platform $error');
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } else if (env.fileLogEnabled) {
    FlutterError.onError = (details) {
      FileLog.record('flutter ${details.exceptionAsString()}');
      FlutterError.presentError(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      FileLog.record('platform $error');
      return false;
    };
  }
  if (!env.isConfigured) {
    return;
  }
  await Supabase.initialize(
    url: env.supabaseUrl,
    publishableKey: env.supabaseAnonKey,
    httpClient: env.fileLogEnabled ? LoggingClient() : null,
  );
  FileLog.record('supabase ready url=${env.supabaseUrl}');
}

class _FileLogLifecycle extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    FileLog.record('lifecycle $state');
  }
}
