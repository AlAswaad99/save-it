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
import 'package:save_it/core/widgets/cached_storage_image.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/core/widgets/save_it_offline_banner.dart';
import 'package:save_it/features/basket/application/basket_controller.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/basket/presentation/basket_bar.dart';
import 'package:save_it/features/basket/presentation/different_restaurant_dialog.dart';
import 'package:save_it/features/location/application/search_origin_controller.dart';
import 'package:save_it/features/profile/data/external_links.dart';
import 'package:save_it/features/restaurant/application/restaurant_controller.dart';
import 'package:save_it/features/restaurant/domain/restaurant_page.dart';
import 'package:save_it/features/restaurant/presentation/item_sheet.dart';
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
        ref
            .read(basketProvider.notifier)
            .reconcile(
              restaurantId: restaurantId,
              maxUnits: data.menu.maxUnits,
              availableByListing: {
                for (final listing in data.menu.listings)
                  listing.id: listing.available,
              },
            ),
      );
    });
    final online = ref.watch(onlineProvider).asData?.value ?? true;
    final cached = ref.watch(restaurantCacheProvider)[restaurantId];
    final data =
        page.asData?.value ?? (page.hasError || page.isLoading ? cached : null);
    final showBar =
        data != null &&
        basket != null &&
        !basket.isEmpty &&
        basket.restaurantId == data.detail.id;
    return Scaffold(
      bottomNavigationBar: showBar
          ? BasketBar(basket: basket, onView: () => context.push('/basket'))
          : null,
      body: Column(
        children: [
          if (!online && data != null)
            SaveItOfflineBanner(message: l10n.offlineLastLoaded),
          Expanded(
            child: data != null
                ? _Body(data: data)
                : page.hasError
                ? SaveItErrorState(
                    title: online
                        ? l10n.galleryErrorTitle
                        : l10n.offlineEmptyTitle,
                    message: online
                        ? l10n.galleryErrorBody
                        : l10n.offlineEmptyBody,
                    onRetry: () =>
                        ref.invalidate(restaurantPageProvider(restaurantId)),
                  )
                : const _RestaurantSkeleton(),
          ),
        ],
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
  final added = await ref
      .read(basketProvider.notifier)
      .tryAdd(restaurantId: detail.id, restaurantName: detail.name, line: line);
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
  await ref
      .read(basketProvider.notifier)
      .replaceWith(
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
    final distance =
        origin == null || detail.latitude == null || detail.longitude == null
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
    final hours =
        detail.isClosed || detail.opensAt == null || detail.closesAt == null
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
        if (detail.logoUrl != null)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 160,
              child: CachedStorageImage(
                bucket: 'restaurant-logos',
                path: detail.logoUrl,
              ),
            ),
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
                    onPressed:
                        detail.latitude == null || detail.longitude == null
                        ? null
                        : () => ref
                              .read(externalLinksProvider)
                              .openDirections(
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
        leading: listing.photoUrl == null
            ? null
            : SizedBox(
                width: 56,
                height: 56,
                child: CachedStorageImage(
                  bucket: 'listing-photos',
                  path: listing.photoUrl,
                ),
              ),
        title: Text(listing.name, style: AppType.label),
        subtitle: Text(
          '${formatAedCompact(listing.price)}  ${formatAedCompact(listing.originalPrice)}',
        ),
        trailing: Text(l10n.itemsLeft(listing.available)),
      ),
    );
  }
}

class _RestaurantSkeleton extends StatelessWidget {
  const _RestaurantSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      key: Key('restaurant-skeleton'),
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 160,
            width: double.infinity,
            child: ColoredBox(color: AppColors.skeleton),
          ),
          SizedBox(height: AppSpacing.md),
          _Bar(width: 200),
          SizedBox(height: AppSpacing.xs),
          _Bar(width: 140),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 16,
      decoration: BoxDecoration(
        color: AppColors.skeleton,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
    );
  }
}
