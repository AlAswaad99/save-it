import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/log/file_log.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/features/auth/data/auth_events.dart';

/// Guest until a stored Supabase session is restored, or the customer signs in.
class AppSessionController extends Notifier<AppSession> {
  @override
  AppSession build() {
    final auth = ref.watch(authEventsProvider);
    final subscription = auth.changes().listen((session) {
      FileLog.record('session auth-event $session');
      state = session;
    });
    ref.onDispose(subscription.cancel);
    unawaited(
      auth.restore().then((session) {
        FileLog.record('session restore ${session ?? 'none'}');
        if (session != null && ref.mounted) {
          state = session;
        }
      }),
    );
    return const AppSession.guest();
  }

  void replace(AppSession session) {
    FileLog.record('session replace $session');
    state = session;
  }

  void signedInCustomer({required bool profileComplete}) {
    final session = AppSession.customer(profileComplete: profileComplete);
    FileLog.record('session signed-in-customer $session');
    state = session;
  }

  Future<void> signOut() async {
    FileLog.record('session sign-out start $state');
    await ref.read(authEventsProvider).signOut();
    state = const AppSession.guest();
    FileLog.record('session sign-out done $state');
  }
}

final appSessionProvider = NotifierProvider<AppSessionController, AppSession>(
  AppSessionController.new,
);
