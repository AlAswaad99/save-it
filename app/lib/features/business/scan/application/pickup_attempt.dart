import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/features/business/reports/data/payout_reports.dart';
import 'package:save_it/features/business/scan/data/pickup_gateway.dart';
import 'package:save_it/features/business/scan/domain/pickup_confirmation.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';

class PickupAttempt {
  const PickupAttempt({
    required this.submitted,
    required this.restaurantName,
    this.collected,
    this.failure,
  });

  final String submitted;
  final String restaurantName;
  final PickupCollected? collected;
  final AppException? failure;

  bool get isCollected => collected != null;
}

class PickupAttemptController extends Notifier<PickupAttempt?> {
  @override
  PickupAttempt? build() {
    ref.watch(appSessionProvider.select((session) => session.role));
    return null;
  }

  /// Confirms [submitted] and stores the result. False when the phone is offline.
  Future<bool> submit(String submitted) async {
    final online = ref.read(onlineProvider).asData?.value ?? true;
    if (!online) {
      return false;
    }
    var restaurantName = '';
    try {
      restaurantName = (await ref.read(businessHomeProvider.future))
          .restaurantName;
    } catch (_) {
      restaurantName = '';
    }
    try {
      final collected = await ref
          .read(pickupGatewayProvider)
          .confirm(submitted);
      state = PickupAttempt(
        submitted: submitted,
        restaurantName: restaurantName,
        collected: collected,
      );
      ref.invalidate(businessHomeProvider);
      ref.invalidate(payoutReportProvider);
    } on AppException catch (error) {
      state = PickupAttempt(
        submitted: submitted,
        restaurantName: restaurantName,
        failure: error,
      );
    } catch (_) {
      state = PickupAttempt(
        submitted: submitted,
        restaurantName: restaurantName,
        failure: const AppException('UNKNOWN'),
      );
    }
    return true;
  }

  void show(PickupAttempt attempt) => state = attempt;
}

final pickupAttemptProvider =
    NotifierProvider<PickupAttemptController, PickupAttempt?>(
      PickupAttemptController.new,
    );

/// Bumps when the scanner should accept another code.
class ScanGate extends Notifier<int> {
  @override
  int build() => 0;

  void resume() => state++;
}

final scanGateProvider = NotifierProvider<ScanGate, int>(ScanGate.new);
