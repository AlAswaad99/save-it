import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/auth/data/public_settings.dart';
import 'package:save_it/features/orders/data/reservation_state.dart';

class CustomerStatus {
  const CustomerStatus({
    required this.status,
    required this.noshowCount,
    required this.warnAt,
    required this.suspendAt,
  });

  final String status;
  final int noshowCount;
  final int warnAt;
  final int suspendAt;

  bool get isWarned => status == 'warned';
  bool get isSuspended => status == 'suspended';

  factory CustomerStatus.fromJson(Map<String, dynamic> json) {
    return CustomerStatus(
      status: json['status'] as String? ?? 'active',
      noshowCount: (json['noshow_count'] as num?)?.toInt() ?? 0,
      warnAt: (json['warn_at'] as num?)?.toInt() ?? 0,
      suspendAt: (json['suspend_at'] as num?)?.toInt() ?? 0,
    );
  }
}

abstract class CustomerStatusRepository {
  Future<CustomerStatus> load();
}

class SupabaseCustomerStatusRepository implements CustomerStatusRepository {
  SupabaseCustomerStatusRepository(this._ref);

  final Ref _ref;

  @override
  Future<CustomerStatus> load() async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return callRpc<CustomerStatus>(
      client,
      'my_status',
      decode: (json) =>
          CustomerStatus.fromJson(Map<String, dynamic>.from(json as Map)),
    );
  }
}

class FixedCustomerStatusRepository implements CustomerStatusRepository {
  const FixedCustomerStatusRepository(this.status);

  final CustomerStatus status;

  @override
  Future<CustomerStatus> load() async => status;
}

final customerStatusRepositoryProvider = Provider<CustomerStatusRepository>(
  SupabaseCustomerStatusRepository.new,
);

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
