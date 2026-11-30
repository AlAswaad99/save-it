import 'package:flutter/material.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/dubai_time.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/l10n/context_l10n.dart';

class RestaurantCard extends StatelessWidget {
  const RestaurantCard({required this.restaurant, required this.onTap, super.key});

  final NearbyRestaurant restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final price = formatAedCompact(restaurant.minPrice);
    final distance = formatDistance(restaurant.distanceM);
    final window = l10n.pickupRange(
      formatDubaiTime(restaurant.windowStart),
      formatDubaiTime(restaurant.windowEnd),
    );
    return Semantics(
      button: true,
      label: '${restaurant.name}, $distance, $window, ${l10n.fromPrice(price)}',
      child: Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('restaurant-${restaurant.id}'),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 140,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ColoredBox(color: AppColors.skeleton),
                    if (restaurant.logoUrl != null)
                      Image.network(
                        restaurant.logoUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) =>
                            const SizedBox.shrink(),
                      ),
                    Positioned(
                      top: AppSpacing.sm,
                      right: AppSpacing.sm,
                      child: _CountPill(
                        label: l10n.itemsLeft(restaurant.itemsLeft),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _Initials(name: restaurant.name),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            restaurant.name,
                            style: AppType.headline,
                          ),
                        ),
                        Text(
                          distance,
                          style: AppType.body.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Expanded(child: Text(window, style: AppType.body)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Row(
                      children: [
                        Text(
                          l10n.fromPrice(price),
                          style: AppType.body.copyWith(
                            color: AppColors.accentText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        child: Text(label, style: AppType.label),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: AppColors.onSuccess,
      foregroundColor: AppColors.primaryText,
      child: Text(
        restaurantInitials(name),
        style: AppType.label.copyWith(color: AppColors.primaryText),
      ),
    );
  }
}
