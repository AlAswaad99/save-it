import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/dubai_time.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/core/widgets/save_it_card.dart';
import 'package:save_it/core/widgets/save_it_empty_state.dart';
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/core/widgets/save_it_loading_state.dart';
import 'package:save_it/features/business/orders/application/restaurant_orders_provider.dart';
import 'package:save_it/features/business/orders/domain/restaurant_order.dart';
import 'package:save_it/features/business/orders/presentation/cancel_order_sheet.dart';
import 'package:save_it/features/business/shared/presentation/business_chrome.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/l10n/context_l10n.dart';

class BusinessOrderDetailScreen extends ConsumerWidget {
  const BusinessOrderDetailScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final orders = ref.watch(restaurantOrdersProvider(null));
    return Scaffold(
      key: const Key('business-order-detail'),
      body: orders.when(
        loading: () => const SaveItLoadingState(),
        error: (error, stack) => SaveItErrorState(
          title: l10n.galleryErrorTitle,
          message: l10n.bizOrdersError,
          onRetry: () => ref.invalidate(restaurantOrdersProvider(null)),
        ),
        data: (rows) {
          final matches = rows.where((order) => order.id == orderId);
          if (matches.isEmpty) {
            return Column(
              children: [
                BusinessHeader(
                  restaurantName: l10n.orderDetailsTitle,
                  onBack: () => context.pop(),
                ),
                SaveItEmptyState(
                  title: l10n.noOrdersTodayTitle,
                  message: l10n.noOrdersTodayBody,
                ),
              ],
            );
          }
          return _Detail(order: matches.first);
        },
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.order});

  final RestaurantOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        BusinessHeader(
          restaurantName: l10n.orderDetailsTitle,
          onBack: () => context.pop(),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(order.customerName, style: AppType.title),
                  ),
                  _DetailStatus(status: order.status),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SaveItCard(
                child: Column(
                  children: [
                    _Row(
                      label: l10n.orderCode,
                      value: spacedOrderCode(order.code),
                    ),
                    _Row(
                      label: l10n.reservedAt,
                      value: l10n.reservedTodayAt(
                        formatDubaiTime(order.reservedAt),
                      ),
                    ),
                    _Row(
                      label: l10n.pickupLabel,
                      value: l10n.todayWindowRange(
                        formatDubaiTime(order.windowStart),
                        formatDubaiTime(order.windowEnd),
                      ),
                    ),
                    const Divider(height: AppSpacing.lg),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.itemsHeader.toUpperCase(),
                        style: AppType.caption.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final item in order.items)
                      _Row(
                        label: l10n.itemTimes(item.name, item.quantity),
                        value: formatAedCompact(item.lineTotal),
                      ),
                    const Divider(height: AppSpacing.lg),
                    _Row(
                      label: l10n.toCollectAtCounter,
                      value: formatAedCompact(order.total),
                      emphasize: true,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.inclVat,
                        style: AppType.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (order.isReserved)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SaveItButton(
                  key: const Key('mark-collected'),
                  label: l10n.actionMarkCollected,
                  onPressed: () => context.push('/business/scan/code'),
                ),
                const SizedBox(height: AppSpacing.xs),
                SaveItButton(
                  key: const Key('cancel-order'),
                  label: l10n.actionCancelOrder,
                  variant: SaveItButtonVariant.secondary,
                  onPressed: () => CancelOrderSheet.show(context, order),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize ? AppType.headline : AppType.body;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: AppSpacing.sm),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _DetailStatus extends StatelessWidget {
  const _DetailStatus({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color, onColor) = switch (status) {
      'collected' => (
        l10n.statusCollected,
        AppColors.onSuccess,
        AppColors.success,
      ),
      'cancelled' => (
        l10n.statusCancelled,
        AppColors.errorContainer,
        AppColors.error,
      ),
      'expired' => (l10n.statusExpired, AppColors.neutral, AppColors.onNeutral),
      _ => (l10n.statusReserved, AppColors.onWarning, AppColors.warning),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        child: Text(label, style: AppType.caption.copyWith(color: onColor)),
      ),
    );
  }
}
