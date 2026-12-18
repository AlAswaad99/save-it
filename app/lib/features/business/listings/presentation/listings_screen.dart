import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_badge.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/core/widgets/save_it_card.dart';
import 'package:save_it/core/widgets/save_it_empty_state.dart';
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/core/widgets/save_it_loading_state.dart';
import 'package:save_it/features/business/listings/application/listings_provider.dart';
import 'package:save_it/features/business/listings/domain/listing_badge.dart';
import 'package:save_it/features/business/listings/domain/listing_form.dart';
import 'package:save_it/features/business/listings/presentation/category_artwork.dart';
import 'package:save_it/features/business/shared/presentation/business_chrome.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';
import 'package:save_it/l10n/context_l10n.dart';

class ListingsScreen extends ConsumerWidget {
  const ListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(businessHomeProvider);
    final listings = ref.watch(restaurantListingsProvider);
    final l10n = context.l10n;
    final name = home.asData?.value.restaurantName ?? '';
    final paused = home.asData?.value.summary.suspended ?? false;
    return KeyedSubtree(
      key: const Key('business-listings'),
      child: Column(
        children: [
          BusinessHeader(restaurantName: name),
          Expanded(
            child: listings.when(
              loading: () => const SaveItLoadingState(),
              error: (error, stack) => Center(
                child: SaveItErrorState(
                  title: l10n.galleryErrorTitle,
                  message: l10n.listingsError,
                  onRetry: () => ref.invalidate(restaurantListingsProvider),
                ),
              ),
              data: (rows) => ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text(l10n.tabListings, style: AppType.display),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: SaveItButton(
                          label: l10n.actionAddListing,
                          onPressed: paused
                              ? null
                              : () => context.push('/business/listings/new'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: SaveItButton(
                          label: l10n.actionRepeatYesterday,
                          variant: SaveItButtonVariant.secondary,
                          onPressed: paused
                              ? null
                              : () => context.push('/business/listings/repeat'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (rows.isEmpty)
                    SaveItEmptyState(
                      title: l10n.listingsEmptyTitle,
                      message: l10n.listingsEmptyBody,
                    )
                  else
                    for (final listing in rows) ...[
                      _ListingRow(listing: listing),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ListingRow extends StatelessWidget {
  const _ListingRow({required this.listing});

  final RestaurantListing listing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SaveItCard(
      child: GestureDetector(
        onTap: () => context.push('/business/listings/${listing.id}'),
        child: Row(
          children: [
            CategoryArtwork(categoryId: listing.categoryId, size: 64),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(listing.name, style: AppType.headline),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: formatFils(listing.discountedFils),
                          style: AppType.label.copyWith(
                            color: AppColors.accentText,
                          ),
                        ),
                        const TextSpan(text: ' '),
                        TextSpan(
                          text: formatFils(listing.originalFils),
                          style: AppType.caption.copyWith(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    l10n.listingsLeft(listing.left, listing.quantity),
                    style: AppType.caption,
                  ),
                ],
              ),
            ),
            SaveItBadge(kind: badgeKind(listing.badge)),
          ],
        ),
      ),
    );
  }
}
