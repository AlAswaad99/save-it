import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/bootstrap.dart';
import 'package:save_it/core/config/env.dart';
import 'package:save_it/core/log/file_log.dart';
import 'package:save_it/core/log/shake_log.dart';
import 'package:save_it/core/router/app_router.dart';
import 'package:save_it/core/theme/app_theme.dart';
import 'package:save_it/core/theme/doodle_background.dart';
import 'package:save_it/l10n/app_localizations.dart';
import 'package:save_it/l10n/context_l10n.dart';

Future<void> main() async {
  await bootstrap();
  final observers = Env.fromDefines.fileLogEnabled
      ? const <ProviderObserver>[FileLogProviderObserver()]
      : const <ProviderObserver>[];
  runApp(ProviderScope(observers: observers, child: const SaveItApp()));
}

class SaveItApp extends ConsumerWidget {
  const SaveItApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final log = ref.watch(envProvider).fileLogEnabled;
    return ShakeLogShare(
      enabled: log && FileLog.active != null,
      child: MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        routerConfig: router,
        theme: buildAppTheme(),
        builder: (context, child) =>
            DoodleBackground(child: child ?? const SizedBox.shrink()),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }
}
