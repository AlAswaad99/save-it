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
import 'package:save_it/features/basket/data/basket_checkout.dart';
import 'package:save_it/features/basket/data/basket_store.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/orders/data/reservation_state.dart';
import 'package:save_it/features/orders/data/reserve_gateway.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/features/orders/presentation/notification_prompt_dialog.dart';
import 'package:save_it/features/orders/domain/reservation.dart';
import 'package:save_it/l10n/context_l10n.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  var _busy = false;
  String? _error;

  Future<void> _confirm(Basket basket) async {
    final restaurantId = basket.restaurantId;
    if (restaurantId == null || _busy) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final outcome = await ref
        .read(reserveControllerProvider)
        .submit(restaurantId: restaurantId, lines: basket.lines);
    if (!mounted) {
      return;
    }
    switch (outcome) {
      case ReserveSuccess(:final reservation):
        final loaded = ref.read(basketCheckoutProvider).asData?.value;
        if (loaded != null) {
          await ref
              .read(pickupPassesProvider.notifier)
              .remember(
                PickupPass.fromBasket(
                  reservation: reservation,
                  basket: basket,
                  checkout: loaded,
                ),
              );
        }
        ref.read(heldReservationProvider.notifier).save(reservation);
        ref.read(stockIssueProvider.notifier).clear();
        await ref.read(basketProvider.notifier).save(const Basket.empty());
        if (!mounted) {
          return;
        }
        await offerReservationNotifications(context: context, ref: ref);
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
          _busy = false;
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
                      busy: _busy,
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
