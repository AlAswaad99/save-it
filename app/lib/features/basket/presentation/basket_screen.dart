import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/dubai_time.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/auth/presentation/sign_in_gate.dart';
import 'package:save_it/features/basket/application/basket_checkout_provider.dart';
import 'package:save_it/features/basket/application/basket_controller.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/basket/domain/basket_checkout.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/orders/application/customer_status_controller.dart';
import 'package:save_it/features/orders/application/reservation_state.dart';
import 'package:save_it/features/orders/domain/reservation.dart';
import 'package:save_it/l10n/app_localizations.dart';
import 'package:save_it/l10n/context_l10n.dart';

class BasketScreen extends ConsumerWidget {
  const BasketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final basket = ref.watch(basketProvider).value ?? const Basket.empty();
    final checkout = ref.watch(basketCheckoutProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.basketTitle),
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
                  : _Body(basket: basket, checkout: data),
            ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.basket, required this.checkout});

  final Basket basket;
  final BasketCheckout checkout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final total = formatAedCompact(basket.total);
    final issue = ref.watch(stockIssueProvider);
    ref.watch(customerStatusProvider);
    final paused = ref.watch(reservationPauseProvider);
    final window = checkout.windowStart != null && checkout.windowEnd != null
        ? '${formatDubaiTime(checkout.windowStart!)} to ${formatDubaiTime(checkout.windowEnd!)}'
        : null;
    final pausedEmail = paused == null || paused.isEmpty ? null : paused;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (issue != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: DecoratedBox(
              key: const Key('stock-changed'),
              decoration: BoxDecoration(
                color: AppColors.errorContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  _stockMessage(l10n, basket, issue),
                  style: AppType.body.copyWith(color: AppColors.error),
                ),
              ),
            ),
          ),
        Text(basket.restaurantName ?? '', style: AppType.headline),
        if (checkout.address != null)
          Text(
            checkout.address!,
            style: AppType.body.copyWith(color: AppColors.textSecondary),
          ),
        if (window != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text('${l10n.pickupToday}  $window'),
        ],
        const SizedBox(height: AppSpacing.md),
        for (final line in basket.lines)
          _Line(
            line: line,
            cap: _cap(checkout.capFor(line.listingId), issue, line.listingId),
            highlighted: issue?.listingId == line.listingId,
            available: issue?.listingId == line.listingId
                ? issue!.available
                : null,
          ),
        const Divider(),
        Row(
          children: [
            Expanded(child: Text(l10n.totalToPay, style: AppType.label)),
            Text(
              total,
              key: const Key('basket-total'),
              style: AppType.headline,
            ),
          ],
        ),
        if (checkout.pricesIncludeVat)
          Text(
            l10n.inclVat,
            style: AppType.caption.copyWith(color: AppColors.textSecondary),
          ),
        const SizedBox(height: AppSpacing.md),
        if (paused != null)
          Text(
            pausedEmail == null
                ? l10n.reservationsPaused
                : l10n.reservationsPausedContact(pausedEmail),
            key: const Key('reservations-paused'),
            style: AppType.body.copyWith(color: AppColors.error),
          )
        else if (checkout.atLimit)
          Text(
            l10n.activeOrderLimit(checkout.activeOrders),
            key: const Key('active-order-limit'),
          )
        else
          Text(l10n.payAtCounter),
        const SizedBox(height: AppSpacing.lg),
        if (paused != null)
          const SizedBox.shrink()
        else if (issue != null)
          SaveItButton(
            label: l10n.updateBasket,
            onPressed: () => unawaited(_applyStock(ref, issue)),
          )
        else
          SaveItButton(
            label: l10n.actionReserve,
            onPressed: checkout.atLimit
                ? null
                : () {
                    if (!checkout.signedIn) {
                      unawaited(SignInGate.show(context, returnTo: '/basket'));
                      return;
                    }
                    context.push('/checkout');
                  },
          ),
        if (paused == null && checkout.atLimit && issue == null) ...[
          const SizedBox(height: AppSpacing.sm),
          SaveItButton(
            label: l10n.actionViewOrders,
            variant: SaveItButtonVariant.secondary,
            onPressed: () => context.go('/orders'),
          ),
        ],
      ],
    );
  }
}

class _Line extends ConsumerWidget {
  const _Line({
    required this.line,
    required this.cap,
    required this.highlighted,
    this.available,
  });

  final BasketLine line;
  final int cap;
  final bool highlighted;
  final int? available;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final each = formatAedCompact(double.tryParse(line.price) ?? 0);
    final lineTotal = formatAedCompact(
      (double.tryParse(line.price) ?? 0) * line.qty,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: DecoratedBox(
        key: highlighted ? Key('stock-issue-${line.listingId}') : null,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: highlighted
              ? Border.all(color: AppColors.error, width: 1.5)
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.onSuccess,
                child: Text(restaurantInitials(line.name)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.name, style: AppType.label),
                    Text(l10n.aedEach(each)),
                    if (available != null && available! > 0)
                      Text(
                        l10n.onlyCountLeft(available!),
                        style: AppType.caption.copyWith(color: AppColors.error),
                      ),
                    Text(lineTotal),
                  ],
                ),
              ),
              IconButton(
                key: Key('remove-${line.listingId}'),
                onPressed: () {
                  unawaited(
                    ref.read(basketProvider.notifier).remove(line.listingId),
                  );
                },
                icon: const Icon(Icons.delete_outline),
              ),
              IconButton(
                key: Key('minus-${line.listingId}'),
                onPressed: line.qty <= 1
                    ? null
                    : () {
                        unawaited(
                          ref
                              .read(basketProvider.notifier)
                              .setQuantity(
                                listingId: line.listingId,
                                quantity: line.qty - 1,
                                cap: cap,
                              ),
                        );
                      },
                icon: const Icon(Icons.remove),
              ),
              Text('${line.qty}', key: Key('qty-${line.listingId}')),
              IconButton(
                key: Key('plus-${line.listingId}'),
                onPressed: line.qty >= cap
                    ? null
                    : () {
                        unawaited(
                          ref
                              .read(basketProvider.notifier)
                              .setQuantity(
                                listingId: line.listingId,
                                quantity: line.qty + 1,
                                cap: cap,
                              ),
                        );
                      },
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

int _cap(int checkoutCap, StockIssue? issue, String listingId) {
  if (issue == null || issue.listingId != listingId) {
    return checkoutCap;
  }
  final next = issue.available < checkoutCap ? issue.available : checkoutCap;
  return next < 0 ? 0 : next;
}

String _stockMessage(AppLocalizations l10n, Basket basket, StockIssue issue) {
  final matches = basket.lines.where(
    (line) => line.listingId == issue.listingId,
  );
  final name = matches.isEmpty ? '' : matches.first.name;
  final lead = issue.available <= 0
      ? l10n.stockChangedGone(name)
      : l10n.stockChanged(name, issue.available);
  return '$lead ${l10n.nothingReserved}';
}

Future<void> _applyStock(WidgetRef ref, StockIssue issue) async {
  await ref
      .read(basketProvider.notifier)
      .setQuantity(
        listingId: issue.listingId,
        quantity: issue.available,
        cap: issue.available < 0 ? 0 : issue.available,
      );
  ref.read(stockIssueProvider.notifier).clear();
}
