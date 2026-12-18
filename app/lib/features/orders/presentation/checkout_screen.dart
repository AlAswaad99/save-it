import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/errors/error_messages.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/dubai_time.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/basket/application/basket_checkout_provider.dart';
import 'package:save_it/features/basket/application/basket_controller.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/basket/domain/basket_checkout.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/orders/application/checkout_controller.dart';
import 'package:save_it/features/orders/application/reservation_state.dart';
import 'package:save_it/features/orders/domain/reservation.dart';
import 'package:save_it/features/orders/presentation/notification_prompt_dialog.dart';
import 'package:save_it/l10n/context_l10n.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String? _error;

  Future<void> _confirm(Basket basket) async {
    final restaurantId = basket.restaurantId;
    if (restaurantId == null || ref.read(checkoutControllerProvider)) {
      return;
    }
    setState(() {
      _error = null;
    });
    final outcome = await ref
        .read(checkoutControllerProvider.notifier)
        .confirm(basket)
        .catchError((Object _) => const ReserveRejected('SI001'));
    if (!mounted) {
      return;
    }
    switch (outcome) {
      case ReserveSuccess(:final reservation):
        try {
          await offerReservationNotifications(context: context, ref: ref);
        } catch (_) {
          // Notification permission is optional after confirmation.
        }
        if (!mounted) {
          return;
        }
        context.go('/orders/${reservation.orderId}');
      case ReserveStockChanged(:final issue):
        ref.read(stockIssueProvider.notifier).show(issue);
        context.go('/basket');
      case ReserveRejected(:final code, :final detail, :final supportEmail):
        if (code == 'SI002') {
          ref.read(reservationPauseProvider.notifier).pause(supportEmail);
          context.go('/basket');
          return;
        }
        setState(() {
          _error = messageForCode(context.l10n, code, detail: detail);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final basket = ref.watch(basketProvider).value ?? const Basket.empty();
    final checkout = ref.watch(basketCheckoutProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.confirmReservationTitle),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: basket.isEmpty
          ? Center(child: Text(l10n.basketEmpty))
          : checkout.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) =>
                  Center(child: Text(l10n.galleryErrorTitle)),
              data: (data) => data == null
                  ? Center(child: Text(l10n.basketEmpty))
                  : _Body(
                      basket: basket,
                      checkout: data,
                      busy: ref.watch(checkoutControllerProvider),
                      error: _error,
                      onConfirm: () => unawaited(_confirm(basket)),
                    ),
            ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.basket,
    required this.checkout,
    required this.busy,
    required this.error,
    required this.onConfirm,
  });

  final Basket basket;
  final BasketCheckout checkout;
  final bool busy;
  final String? error;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final window = checkout.windowStart != null && checkout.windowEnd != null
        ? l10n.pickupTodayRange(
            formatDubaiTime(checkout.windowStart!),
            formatDubaiTime(checkout.windowEnd!),
          )
        : null;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.onSuccess,
                      child: Text(
                        restaurantInitials(basket.restaurantName ?? ''),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            basket.restaurantName ?? '',
                            style: AppType.label,
                          ),
                          if (checkout.address != null)
                            Text(checkout.address!, style: AppType.caption),
                        ],
                      ),
                    ),
                  ],
                ),
                if (window != null) ...[
                  const Divider(height: AppSpacing.lg),
                  Text(
                    l10n.pickupWindowLabel,
                    style: AppType.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(window, style: AppType.label),
                ],
                const Divider(height: AppSpacing.lg),
                Text(
                  l10n.itemsLabel,
                  style: AppType.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                for (final line in basket.lines)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(l10n.itemTimes(line.name, line.qty)),
                        ),
                        Text(
                          formatAedCompact(
                            (double.tryParse(line.price) ?? 0) * line.qty,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: Text(l10n.totalToPay, style: AppType.label),
                    ),
                    Text(
                      formatAedCompact(basket.total),
                      key: const Key('checkout-total'),
                      style: AppType.headline,
                    ),
                  ],
                ),
                if (checkout.pricesIncludeVat)
                  Text(l10n.inclVat, style: AppType.caption),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.onWarning,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              l10n.noShowWarning,
              style: AppType.body.copyWith(color: AppColors.warning),
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            error!,
            key: const Key('checkout-error'),
            style: AppType.body.copyWith(color: AppColors.error),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        SaveItButton(
          label: l10n.confirmReservation,
          isLoading: busy,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}
