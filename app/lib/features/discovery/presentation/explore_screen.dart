import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/features/discovery/data/discovery_repository.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/discovery/presentation/restaurant_card.dart';
import 'package:save_it/features/location/data/device_location.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/search_origin.dart';
import 'package:save_it/features/location/presentation/location_sheet.dart';
import 'package:save_it/l10n/context_l10n.dart';

const gpsRefreshAfter = Duration(minutes: 10);

/// Empty until the no-show banner is wired in week 7 (C-25).
final noshowWarningProvider = Provider<String?>((ref) => null);

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen>
    with WidgetsBindingObserver {
  var _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybePrompt());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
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
    final warning = ref.watch(noshowWarningProvider);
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
    final page = discovery.asData?.value;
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
              _LocationBar(
                label: place,
                originKey: origin == null
                    ? null
                    : Key('origin-${origin.latitude}-${origin.longitude}'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                key: const Key('explore-search'),
                decoration: InputDecoration(
                  hintText: l10n.searchRestaurants,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _Chips(categories: page?.categories ?? const []),
              const SizedBox(height: AppSpacing.sm),
              if (discovery.hasError)
                SaveItErrorState(
                  title: l10n.galleryErrorTitle,
                  message: l10n.galleryErrorBody,
                  onRetry: () => ref.invalidate(discoveryProvider),
                )
              else if (discovery.isLoading)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                )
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
                      : Text(warning),
                ),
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
              child: Icon(Icons.location_on_outlined, color: AppColors.primaryText),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.showingFoodNear,
                    style: AppType.caption.copyWith(color: AppColors.textSecondary),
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
  const _Chips({required this.categories});

  final List<MenuCategory> categories;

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
            onPressed: () {},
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
