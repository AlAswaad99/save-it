import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/dubai_time.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/auth/presentation/sign_in_gate.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/orders/application/orders_controller.dart';
import 'package:save_it/features/orders/domain/customer_order.dart';
import 'package:save_it/l10n/app_localizations.dart';
import 'package:save_it/l10n/context_l10n.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final guest = ref.watch(appSessionProvider).role == AppRole.guest;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabOrders)),
      body: guest
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.guestOrdersTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.guestOrdersBody),
                  const SizedBox(height: AppSpacing.lg),
                  SaveItButton(
                    label: l10n.actionContinueWithEmail,
                    onPressed: () => unawaited(
                      SignInGate.show(context, returnTo: '/orders'),
                    ),
                  ),
                ],
              ),
            )
          : const OrderHistory(),
    );
  }
}

class OrderHistory extends ConsumerStatefulWidget {
  const OrderHistory({super.key});

  @override
  ConsumerState<OrderHistory> createState() => _OrderHistoryState();
}

class _OrderHistoryState extends ConsumerState<OrderHistory> {
  var _past = false;

  Future<void> _reload() async {
    ref.invalidate(customerOrdersProvider);
    ref.invalidate(pastOrdersProvider);
    ref.invalidate(finishedOrderProvider);
    try {
      await ref.read(
        (_past ? pastOrdersProvider : customerOrdersProvider).future,
      );
    } catch (_) {
      // The list shows the error itself.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final orders = ref.watch(
      _past ? pastOrdersProvider : customerOrdersProvider,
    );
    return Column(
      children: [
        const OrdersRefresh(),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.ordersActive)),
              ButtonSegment(value: true, label: Text(l10n.ordersPast)),
            ],
            selected: {_past},
            onSelectionChanged: (value) => setState(() => _past = value.first),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _reload,
            child: orders.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 160),
                  Center(child: Text(l10n.ordersLoadFailed)),
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: SaveItButton(label: l10n.retry, onPressed: _reload),
                  ),
                ],
              ),
              data: (data) {
                final rows = _past ? data.past : data.active;
                final now = ref.watch(clockProvider)();
                if (rows.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 160),
                      Center(
                        child: Text(
                          _past ? l10n.ordersEmptyPast : l10n.ordersPlaceholder,
                        ),
                      ),
                    ],
                  );
                }
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    for (final order in rows)
                      OrderCard(order: order, now: now, past: _past),
                    if (_past && data.hasMore)
                      TextButton(
                        onPressed: data.loadingMore
                            ? null
                            : ref.read(pastOrdersProvider.notifier).nextPage,
                        child: data.loadingMore
                            ? const CircularProgressIndicator()
                            : Text(
                                data.pageFailed
                                    ? l10n.retry
                                    : l10n.ordersLoadMore,
                              ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class OrderCard extends StatelessWidget {
  const OrderCard({
    required this.order,
    required this.now,
    required this.past,
    super.key,
  });

  final CustomerOrder order;
  final DateTime now;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final when = past
        ? formatDubaiDay(order.reservedAt ?? order.windowStart)
        : sameDubaiDay(order.windowStart, now)
        ? l10n.todayPickupRange(
            formatDubaiTime(order.windowStart),
            formatDubaiTime(order.windowEnd),
          )
        : '${formatDubaiDay(order.windowStart)} · ${formatDubaiTime(order.windowStart)} to ${formatDubaiTime(order.windowEnd)}';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          key: Key('order-card-${order.id}'),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: () => context.push('/orders/${order.id}'),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(order.restaurantName, style: AppType.label),
                    ),
                    _StatusChip(status: order.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(when, style: AppType.caption),
                Text(
                  l10n.orderCardMeta(
                    order.itemCount,
                    formatAedCompact(order.total),
                  ),
                  style: AppType.caption,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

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

class OrdersRefresh extends ConsumerStatefulWidget {
  const OrdersRefresh({super.key});

  @override
  ConsumerState<OrdersRefresh> createState() => _OrdersRefreshState();
}

class _OrdersRefreshState extends ConsumerState<OrdersRefresh>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(customerOrdersProvider);
      ref.invalidate(pastOrdersProvider);
      ref.invalidate(finishedOrderProvider);
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

String cancelReasonText(AppLocalizations l10n, CustomerOrder order) {
  return switch (order.cancelReason) {
    'sold_out' => l10n.reasonSoldOut,
    'closing_early' => l10n.reasonClosingEarly,
    'customer_request' => l10n.reasonCustomerRequest,
    'other' => order.cancelNote ?? '',
    _ => order.cancelNote ?? '',
  };
}
