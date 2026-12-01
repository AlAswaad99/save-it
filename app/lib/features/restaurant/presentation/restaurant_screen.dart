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
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/features/basket/data/basket_store.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/basket/presentation/basket_bar.dart';
import 'package:save_it/features/basket/presentation/different_restaurant_dialog.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/profile/data/external_links.dart';
import 'package:save_it/features/restaurant/data/restaurant_repository.dart';
import 'package:save_it/features/restaurant/presentation/item_sheet.dart';
import 'package:save_it/features/restaurant/domain/restaurant_page.dart';
import 'package:save_it/l10n/context_l10n.dart';

class RestaurantScreen extends ConsumerWidget {
  const RestaurantScreen({required this.restaurantId, super.key});

  final String restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final page = ref.watch(restaurantPageProvider(restaurantId));
    final basket = ref.watch(basketProvider).value;
    ref.listen(restaurantPageProvider(restaurantId), (previous, next) {
      final data = next.asData?.value;
      if (data == null) {
        return;
      }
      unawaited(
        ref.read(basketProvider.notifier).reconcile(
          restaurantId: restaurantId,
          maxUnits: data.menu.maxUnits,
          availableByListing: {
            for (final listing in data.menu.listings)
              listing.id: listing.available,
          },
        ),
      );
    });
    final data = page.asData?.value;
    final showBar =
        data != null &&
        basket != null &&
        !basket.isEmpty &&
        basket.restaurantId == data.detail.id;
    return Scaffold(
      bottomNavigationBar: showBar
          ? BasketBar(
              basket: basket,
              onView: () => context.push('/basket'),
            )
          : null,
      body: page.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => SaveItErrorState(
          title: l10n.galleryErrorTitle,
          message: l10n.galleryErrorBody,
          onRetry: () => ref.invalidate(restaurantPageProvider(restaurantId)),
        ),
        data: (data) => _Body(data: data),
      ),
    );
  }
}

Future<void> _addListing(
  BuildContext context,
  WidgetRef ref, {
  required RestaurantDetail detail,
  required RestaurantListing listing,
  required int maxUnits,
}) async {
  final qty = await ItemSheet.show(
    context,
    listing: listing,
    restaurantName: detail.name,
    maxUnits: maxUnits,
  );
  if (qty == null || !context.mounted) {
    return;
  }
  final line = BasketLine(
    listingId: listing.id,
    qty: qty,
    name: listing.name,
    price: listing.price.toStringAsFixed(2),
  );
  final added = await ref.read(basketProvider.notifier).tryAdd(
    restaurantId: detail.id,
    restaurantName: detail.name,
    line: line,
  );
  if (added || !context.mounted) {
    return;
  }
  final current = ref.read(basketProvider).value;
  final clear = await DifferentRestaurantDialog.show(
    context,
    currentRestaurant: current?.restaurantName ?? '',
    itemName: listing.name,
    nextRestaurant: detail.name,
  );
  if (!clear || !context.mounted) {
    return;
  }
  await ref.read(basketProvider.notifier).replaceWith(
    restaurantId: detail.id,
    restaurantName: detail.name,
    line: line,
  );
}

class _Body extends ConsumerWidget {
  const _Body({required this.data});

  final RestaurantPageData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final detail = data.detail;
    final origin = ref.watch(searchOriginProvider).value;
    final distance = origin == null ||
            detail.latitude == null ||
            detail.longitude == null
        ? null
        : formatDistance(
            metresBetween(
              origin.latitude,
              origin.longitude,
              detail.latitude!,
              detail.longitude!,
            ),
          );
    final place = [
      if (detail.address != null && detail.address!.isNotEmpty) detail.address,
      if (detail.areaName != null) detail.areaName,
    ].join(', ');
    final hours = detail.isClosed || detail.opensAt == null || detail.closesAt == null
        ? l10n.closedToday
        : l10n.openingHoursToday(detail.opensAt!, detail.closesAt!);
    final window = detail.windowStart != null && detail.windowEnd != null
        ? '${formatDubaiTime(detail.windowStart!)} to ${formatDubaiTime(detail.windowEnd!)}'
        : null;
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back),
          ),
          pinned: true,
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(detail.name, style: AppType.title),
              if (place.isNotEmpty)
                Text(
                  distance == null ? place : '$place · $distance',
                  style: AppType.body.copyWith(color: AppColors.textSecondary),
                ),
              const SizedBox(height: AppSpacing.md),
              Text(hours, style: AppType.body),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      window == null
                          ? l10n.pickupToday
                          : '${l10n.pickupToday}\n$window',
                      style: AppType.label,
                    ),
                  ),
                  SaveItButton(
                    key: const Key('directions'),
                    label: l10n.directions,
                    variant: SaveItButtonVariant.secondary,
                    onPressed: detail.latitude == null || detail.longitude == null
                        ? null
                        : () => ref.read(externalLinksProvider).openDirections(
                            latitude: detail.latitude!,
                            longitude: detail.longitude!,
                          ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.availableToday, style: AppType.headline),
              const SizedBox(height: AppSpacing.sm),
              for (final listing in data.menu.listings)
                _ListingRow(
                  listing: listing,
                  onTap: () {
                    unawaited(
                      _addListing(
                        context,
                        ref,
                        detail: detail,
                        listing: listing,
                        maxUnits: data.menu.maxUnits,
                      ),
                    );
                  },
                ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _ListingRow extends StatelessWidget {
  const _ListingRow({required this.listing, required this.onTap});

  final RestaurantListing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(listing.name, style: AppType.label),
        subtitle: Text(
          '${formatAedCompact(listing.price)}  ${formatAedCompact(listing.originalPrice)}',
        ),
        trailing: Text(l10n.itemsLeft(listing.available)),
      ),
    );
  }
}
