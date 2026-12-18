import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/features/auth/data/public_settings.dart';
import 'package:save_it/features/orders/application/reservation_state.dart';
import 'package:save_it/features/orders/data/supabase_customer_status_repository.dart';
import 'package:save_it/features/orders/domain/customer_status_repository.dart';

class CustomerStatusController extends AsyncNotifier<CustomerStatus?> {
  @override
  Future<CustomerStatus?> build() async {
    final session = ref.watch(appSessionProvider);
    if (session.role != AppRole.customer) {
      return null;
    }
    final CustomerStatus status;
    try {
      status = await ref.watch(customerStatusRepositoryProvider).load();
    } on StateError {
      return null;
    }
    if (status.isSuspended) {
      unawaited(_pause());
    }
    return status;
  }

  Future<void> _pause() async {
    String? email;
    try {
      email = await ref.read(supportEmailProvider.future);
    } catch (_) {
      email = null;
    }
    if (!ref.mounted) {
      return;
    }
    ref
        .read(reservationPauseProvider.notifier)
        .pause(email == null || email.isEmpty ? null : email);
  }
}

final customerStatusProvider =
    AsyncNotifierProvider<CustomerStatusController, CustomerStatus?>(
      CustomerStatusController.new,
    );

class NoShowDismissal extends Notifier<bool> {
  @override
  bool build() => false;

  void dismiss() => state = true;
}

final noShowDismissalProvider = NotifierProvider<NoShowDismissal, bool>(
  NoShowDismissal.new,
);
