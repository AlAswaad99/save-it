import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/core/widgets/save_it_offline_banner.dart';
import 'package:save_it/features/discovery/data/discovery_repository.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/discovery/presentation/explore_skeleton.dart';
import 'package:save_it/features/discovery/presentation/filters_sheet.dart';
import 'package:save_it/features/discovery/presentation/restaurant_card.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/core/widgets/save_it_empty_state.dart';
import 'package:save_it/features/location/data/device_location.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/search_origin.dart';
import 'package:save_it/features/location/presentation/location_sheet.dart';
import 'package:save_it/features/orders/data/customer_status.dart';
import 'package:save_it/l10n/context_l10n.dart';

const gpsRefreshAfter = Duration(minutes: 10);

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen>
    with WidgetsBindingObserver {
  var _sheetOpen = false;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybePrompt());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshGpsIfStale());
    }
  }

  Future<void> _maybePrompt() async {
    final origin = ref.read(searchOriginProvider);
    if (!origin.hasValue || origin.value != null || _sheetOpen || !mounted) {
      return;
    }
    _sheetOpen = true;
    await LocationSheet.show(context);
    _sheetOpen = false;
  }

  Future<void> _refreshGpsIfStale() async {
    final origin = ref.read(searchOriginProvider).value;
    if (origin == null || !origin.isGps) {
      return;
    }
    final age = ref.read(clockProvider)().toUtc().difference(origin.fixedAt);
    if (age < gpsRefreshAfter) {
      return;
    }
    final point = await ref
        .read(deviceLocationProvider)
        .currentPosition(timeout: locationTimeout);
    if (point == null || !mounted) {
      return;
    }
    await ref
        .read(searchOriginProvider.notifier)
        .save(
          SearchOrigin(
            latitude: point.latitude,
            longitude: point.longitude,
            isGps: true,
            fixedAt: ref.read(clockProvider)().toUtc(),
          ),
        );
  }

  Future<void> _refresh() async {
    ref.invalidate(discoveryProvider);
    await ref.read(discoveryProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final origin = ref.watch(searchOriginProvider).value;
    final discovery = ref.watch(discoveryProvider);
    final account = ref.watch(customerStatusProvider).asData?.value;
    final dismissed = ref.watch(noShowDismissalProvider);
    final warning = account != null && account.isWarned && !dismissed
        ? l10n.missedPickups(account.noshowCount)
        : null;
    final online = ref.watch(onlineProvider).asData?.value ?? true;
    ref.listen(searchOriginProvider, (previous, next) {
      if (next.hasValue && next.value == null) {
        unawaited(_maybePrompt());
      }
    });
    final place = origin == null
        ? l10n.tabExplore
        : origin.isGps
        ? (origin.areaName == null
              ? l10n.currentLocation
              : '${l10n.currentLocation} · ${origin.areaName}')
        : (origin.areaName ?? l10n.tabExplore);
    final cached = ref.watch(discoveryCacheProvider);
    final DiscoveryPage? page = discovery.hasError || discovery.isLoading
        ? cached
        : discovery.asData?.value;
    final filter = ref.watch(discoveryFilterProvider);
    final searching = filter.query.trim().isNotEmpty;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            key: const Key('explore-list'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            children: [
              if (!searching)
                _LocationBar(
                  label: place,
                  originKey: origin == null
                      ? null
                      : Key('origin-${origin.latitude}-${origin.longitude}'),
                ),
              if (!searching) const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  if (searching)
                    IconButton(
                      key: const Key('search-back'),
                      onPressed: () {
                        _search.clear();
                        ref.read(discoveryFilterProvider.notifier).setQuery('');
                      },
                      icon: const Icon(Icons.arrow_back),
                    ),
                  Expanded(
                    child: TextField(
                      key: const Key('explore-search'),
                      controller: _search,
                      onChanged: (value) => ref
                          .read(discoveryFilterProvider.notifier)
                          .setQuery(value),
                      decoration: InputDecoration(
                        hintText: l10n.searchRestaurants,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: searching
                            ? IconButton(
                                onPressed: () {
                                  _search.clear();
                                  ref
                                      .read(discoveryFilterProvider.notifier)
                                      .setQuery('');
                                },
                                icon: const Icon(Icons.close),
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
              if (!searching) ...[
                const SizedBox(height: AppSpacing.sm),
                _Chips(
                  categories: page?.categories ?? const [],
                  tags: page?.tags ?? const [],
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (!online && page != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: SaveItOfflineBanner(message: l10n.offlineLastLoaded),
                ),
              if (page == null && discovery.hasError)
                SaveItErrorState(
                  title: online
                      ? l10n.galleryErrorTitle
                      : l10n.offlineEmptyTitle,
                  message: online
                      ? l10n.galleryErrorBody
                      : l10n.offlineEmptyBody,
                  onRetry: () => ref.invalidate(discoveryProvider),
                )
              else if (page == null && discovery.isLoading)
                const ExploreSkeleton()
              else if (page != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.restaurantsWithin(
                          page.restaurants.length,
                          formatRadius(page.radiusM),
                        ),
                        style: AppType.label,
                      ),
                    ),
                    Text(
                      l10n.nearestFirst,
                      style: AppType.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                KeyedSubtree(
                  key: const Key('noshow-warning-slot'),
                  child: warning == null
                      ? const SizedBox.shrink()
                      : Material(
                          color: AppColors.onWarning,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Row(
                              children: [
                                Expanded(child: Text(warning)),
                                IconButton(
                                  key: const Key('dismiss-noshow'),
                                  tooltip: l10n.dismiss,
                                  onPressed: () => ref
                                      .read(noShowDismissalProvider.notifier)
                                      .dismiss(),
                                  icon: const Icon(Icons.close),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
                if (page.restaurants.isEmpty)
                  filter.isOpen
                      ? _NoMatch(
                          onClear: () {
                            _search.clear();
                            ref.read(discoveryFilterProvider.notifier).clear();
                          },
                        )
                      : _NothingNearby(
                          onChangeArea: () => context.push('/area'),
                        )
                else
                  for (final restaurant in page.restaurants)
                    RestaurantCard(
                      restaurant: restaurant,
                      onTap: () => context.push('/restaurant/${restaurant.id}'),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationBar extends StatelessWidget {
  const _LocationBar({required this.label, this.originKey});

  final String label;
  final Key? originKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InkWell(
      key: const Key('explore-location'),
      onTap: () => context.push('/area'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.onSuccess,
              child: Icon(
                Icons.location_on_outlined,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.showingFoodNear,
                    style: AppType.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(label, key: originKey, style: AppType.label),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down),
          ],
        ),
      ),
    );
  }
}

class _Chips extends ConsumerWidget {
  const _Chips({required this.categories, required this.tags});

  final List<MenuCategory> categories;
  final List<DietaryTag> tags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = ref.watch(discoveryFilterProvider).categoryId;
    return SizedBox(
      height: 40,
      child: ListView(
        key: const Key('explore-filters'),
        scrollDirection: Axis.horizontal,
        children: [
          ActionChip(
            avatar: const Icon(Icons.tune, size: 18),
            label: Text(l10n.filters),
            onPressed: () =>
                FiltersSheet.show(context, categories: categories, tags: tags),
          ),
          for (final category in categories)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xs),
              child: FilterChip(
                label: Text(category.name),
                selected: selected == category.id,
                onSelected: (_) => ref
                    .read(discoveryFilterProvider.notifier)
                    .toggleCategory(category.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _NothingNearby extends StatelessWidget {
  const _NothingNearby({required this.onChangeArea});

  final VoidCallback onChangeArea;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        SaveItEmptyState(
          title: l10n.emptyNearbyTitle,
          message: l10n.emptyNearbyBody,
        ),
        SaveItButton(label: l10n.actionChangeArea, onPressed: onChangeArea),
      ],
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        SaveItEmptyState(
          title: l10n.emptySearchTitle,
          message: l10n.emptySearchBody,
        ),
        SaveItButton(
          label: l10n.actionClearSearch,
          variant: SaveItButtonVariant.secondary,
          onPressed: onClear,
        ),
      ],
    );
  }
}
