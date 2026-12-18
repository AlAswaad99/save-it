import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/dubai_time.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/core/widgets/save_it_card.dart';
import 'package:save_it/core/widgets/save_it_empty_state.dart';
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/core/widgets/save_it_loading_state.dart';
import 'package:save_it/core/widgets/save_it_offline_banner.dart';
import 'package:save_it/features/business/orders/application/restaurant_orders_provider.dart';
import 'package:save_it/features/business/orders/domain/restaurant_order.dart';
import 'package:save_it/features/business/shared/presentation/business_chrome.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';
import 'package:save_it/l10n/context_l10n.dart';

class BusinessOrdersScreen extends ConsumerStatefulWidget {
  const BusinessOrdersScreen({super.key});

  @override
  ConsumerState<BusinessOrdersScreen> createState() =>
      _BusinessOrdersScreenState();
}

class _BusinessOrdersScreenState extends ConsumerState<BusinessOrdersScreen> {
  String? _status;

  Future<void> _reload() async {
    ref.invalidate(restaurantOrdersProvider(_status));
    try {
      await ref.read(restaurantOrdersProvider(_status).future);
    } catch (_) {
      // The list shows the error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final home = ref.watch(businessHomeProvider);
    final online = ref.watch(onlineProvider).asData?.value ?? true;
    final orders = ref.watch(restaurantOrdersProvider(_status));
    final filters = <(String?, String)>[
      (null, l10n.filterAll),
      ('reserved', l10n.filterReserved),
      ('collected', l10n.filterCollected),
      ('cancelled', l10n.filterCancelled),
      ('expired', l10n.filterExpired),
    ];
    return KeyedSubtree(
      key: const Key('business-orders'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BusinessHeader(
            restaurantName: home.asData?.value.restaurantName ?? '',
          ),
          if (!online) SaveItOfflineBanner(message: l10n.bizOfflineBody),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _reload,
              child: orders.when(
                loading: () => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [SizedBox(height: 120), SaveItLoadingState()],
                ),
                error: (error, stack) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 80),
                    SaveItErrorState(
                      title: l10n.galleryErrorTitle,
                      message: l10n.bizOrdersError,
                      onRetry: () =>
                          ref.invalidate(restaurantOrdersProvider(_status)),
                    ),
                  ],
                ),
                data: (rows) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Text(l10n.tabOrders, style: AppType.display),
                    Text(
                      l10n.ordersSubtitle,
                      style: AppType.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Material(
                      color: Colors.transparent,
                      child: SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: filters.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: AppSpacing.xs),
                          itemBuilder: (context, index) {
                            final filter = filters[index];
                            final selected = _status == filter.$1;
                            return FilterChip(
                              key: Key('order-filter-${filter.$1 ?? 'all'}'),
                              label: Text(filter.$2),
                              selected: selected,
                              showCheckmark: selected,
                              onSelected: (_) =>
                                  setState(() => _status = filter.$1),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (rows.isEmpty)
                      SaveItEmptyState(
                        title: l10n.noOrdersTodayTitle,
                        message: l10n.noOrdersTodayBody,
                      )
                    else
                      for (final order in rows)
                        _OrderCard(
                          order: order,
                          onTap: () =>
                              context.push('/business/orders/${order.id}'),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final RestaurantOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = order.items
        .map((item) => l10n.itemTimes(item.name, item.quantity))
        .join(', ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: SaveItCard(
        child: GestureDetector(
          key: Key('restaurant-order-${order.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (order.isReserved) ...[
                    const ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.warning,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(width: 8, height: 8),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Expanded(
                    child: Text(order.customerName, style: AppType.headline),
                  ),
                  _StatusChip(status: order.status),
                ],
              ),
              if (items.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(items, style: AppType.body),
              ],
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l10n.itemCountLabel(order.itemCount)} · ${formatDubaiTime(order.reservedAt)}',
                      style: AppType.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Text(formatAedCompact(order.total), style: AppType.label),
                ],
              ),
            ],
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
