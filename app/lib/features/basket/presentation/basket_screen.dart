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
import 'package:save_it/features/basket/data/basket_checkout.dart';
import 'package:save_it/features/basket/data/basket_store.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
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
              error: (error, stack) => Center(child: Text(l10n.galleryErrorTitle)),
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
    final window = checkout.windowStart != null && checkout.windowEnd != null
        ? '${formatDubaiTime(checkout.windowStart!)} to ${formatDubaiTime(checkout.windowEnd!)}'
        : null;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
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
          _Line(line: line, cap: checkout.capFor(line.listingId)),
        const Divider(),
        Row(
          children: [
            Expanded(child: Text(l10n.totalToPay, style: AppType.label)),
            Text(total, key: const Key('basket-total'), style: AppType.headline),
          ],
        ),
        if (checkout.pricesIncludeVat)
          Text(
            l10n.inclVat,
            style: AppType.caption.copyWith(color: AppColors.textSecondary),
          ),
        const SizedBox(height: AppSpacing.md),
        if (checkout.atLimit)
          Text(
            l10n.activeOrderLimit(checkout.activeOrders),
            key: const Key('active-order-limit'),
          )
        else
          Text(l10n.payAtCounter),
        const SizedBox(height: AppSpacing.lg),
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
        if (checkout.atLimit) ...[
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
  const _Line({required this.line, required this.cap});

  final BasketLine line;
  final int cap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final each = formatAedCompact(double.tryParse(line.price) ?? 0);
    final lineTotal = formatAedCompact((double.tryParse(line.price) ?? 0) * line.qty);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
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
                      ref.read(basketProvider.notifier).setQuantity(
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
                      ref.read(basketProvider.notifier).setQuantity(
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
    );
  }
}
