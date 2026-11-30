import 'package:flutter/material.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/l10n/context_l10n.dart';

class BasketBar extends StatelessWidget {
  const BasketBar({required this.basket, required this.onView, super.key});

  final Basket basket;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Material(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          key: const Key('basket-bar'),
          onTap: onView,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.basketBar(
                      basket.itemCount,
                      formatAedCompact(basket.total),
                    ),
                    style: const TextStyle(color: AppColors.onPrimary),
                  ),
                ),
                Text(
                  l10n.viewBasket,
                  style: const TextStyle(color: AppColors.onPrimary),
                ),
                const Icon(Icons.chevron_right, color: AppColors.onPrimary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
