import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/dubai_time.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/orders/data/reservation_state.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/features/profile/data/external_links.dart';
import 'package:save_it/l10n/context_l10n.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final passes = ref.watch(pickupPassesProvider);
    final pass = passes.asData?.value[orderId];
    final online = ref.watch(onlineProvider).asData?.value ?? true;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          pass == null || pass.isReserved
              ? l10n.pickupPassTitle
              : l10n.orderDetailsTitle,
        ),
        leading: IconButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/orders'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: passes.isLoading
          ? const Center(child: CircularProgressIndicator())
          : pass == null
          ? Center(child: Text(l10n.ordersPlaceholder))
          : pass.isReserved
          ? PickupPassView(pass: pass, offline: !online)
          : Center(child: Text(l10n.ordersPlaceholder)),
    );
  }
}

class PickupQrCode extends StatelessWidget {
  const PickupQrCode({required this.payload, super.key});

  final String payload;

  @override
  Widget build(BuildContext context) {
    return QrImageView(
      data: payload,
      size: 200,
      backgroundColor: AppColors.surface,
      semanticsLabel: payload,
    );
  }
}

class PickupPassView extends ConsumerWidget {
  const PickupPassView({required this.pass, this.offline = false, super.key});

  final PickupPass pass;
  final bool offline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = ref.watch(clockProvider)();
    final countdown = windowCountdown(pass.windowEnd, now);
    final countdownText = countdown.closed
        ? l10n.windowClosed
        : countdown.hours > 0
        ? l10n.closesInHours(countdown.hours, countdown.minutes)
        : l10n.closesInMinutes(countdown.minutes);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (offline)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: DecoratedBox(
              key: const Key('offline-pass'),
              decoration: BoxDecoration(
                color: AppColors.neutral,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  l10n.offlinePass,
                  style: AppType.body.copyWith(color: AppColors.onNeutral),
                ),
              ),
            ),
          ),
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.onWarning,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    child: Text(
                      l10n.statusReserved,
                      style: AppType.caption.copyWith(color: AppColors.warning),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PickupQrCode(payload: pickupQrPayload(pass.code)),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  spacedOrderCode(pass.code),
                  key: const Key('pickup-code'),
                  style: AppType.display,
                ),
                Text(
                  l10n.showCode,
                  textAlign: TextAlign.center,
                  style: AppType.caption,
                ),
                const Divider(height: AppSpacing.lg),
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.onSuccess,
                      child: Text(restaurantInitials(pass.restaurantName)),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(pass.restaurantName, style: AppType.label),
                          if (pass.address.isNotEmpty)
                            Text(pass.address, style: AppType.caption),
                        ],
                      ),
                    ),
                    if (pass.latitude != null && pass.longitude != null)
                      SaveItButton(
                        label: l10n.directions,
                        variant: SaveItButtonVariant.text,
                        onPressed: () {
                          final latitude = pass.latitude;
                          final longitude = pass.longitude;
                          if (latitude == null || longitude == null) {
                            return;
                          }
                          unawaited(
                            ref
                                .read(externalLinksProvider)
                                .openDirections(
                                  latitude: latitude,
                                  longitude: longitude,
                                ),
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.pickupTodayRange(
                      formatDubaiTime(pass.windowStart),
                      formatDubaiTime(pass.windowEnd),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    countdownText,
                    key: const Key('pickup-countdown'),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final item in pass.items)
                  Row(
                    children: [
                      Expanded(
                        child: Text(l10n.itemTimes(item.name, item.quantity)),
                      ),
                      Text(formatAedCompact(item.lineTotal)),
                    ],
                  ),
                const Divider(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: Text(l10n.toPayAtCounter, style: AppType.label),
                    ),
                    Text(formatAedCompact(pass.total), style: AppType.headline),
                  ],
                ),
                if (pass.pricesIncludeVat)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(l10n.inclVat, style: AppType.caption),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
