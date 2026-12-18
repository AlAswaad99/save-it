import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/discovery/application/discovery_controller.dart';
import 'package:save_it/features/discovery/data/supabase_discovery_repository.dart';
import 'package:save_it/features/discovery/domain/discovery_filter.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/location/application/search_origin_controller.dart';
import 'package:save_it/l10n/context_l10n.dart';

class FiltersSheet extends ConsumerStatefulWidget {
  const FiltersSheet({required this.categories, required this.tags, super.key});

  final List<MenuCategory> categories;
  final List<DietaryTag> tags;

  static Future<void> show(
    BuildContext context, {
    required List<MenuCategory> categories,
    required List<DietaryTag> tags,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => FiltersSheet(categories: categories, tags: tags),
    );
  }

  @override
  ConsumerState<FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends ConsumerState<FiltersSheet> {
  late DiscoveryFilter _draft;
  int? _count;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(discoveryFilterProvider);
    _refreshCount();
  }

  void _refreshCount() {
    final origin = ref.read(searchOriginProvider).value;
    if (origin == null) {
      _count = 0;
      return;
    }
    unawaited(
      ref
          .read(discoveryRepositoryProvider)
          .load(origin: origin, filter: _draft)
          .then((page) {
            if (mounted) {
              setState(() => _count = page.restaurants.length);
            }
          }),
    );
  }

  void _update(DiscoveryFilter next) {
    setState(() {
      _draft = next;
      _count = null;
    });
    _refreshCount();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = _count;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.filters, style: AppType.title)),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Text(l10n.filterCategory, style: AppType.headline),
              ),
              Text(
                l10n.filterChooseOne,
                style: AppType.body.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final category in widget.categories)
                FilterChip(
                  label: Text(category.name),
                  selected: _draft.categoryId == category.id,
                  onSelected: (_) => _update(
                    _draft.categoryId == category.id
                        ? _draft.copyWith(clearCategory: true)
                        : _draft.copyWith(categoryId: category.id),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(l10n.filterDietary, style: AppType.headline),
              ),
              Text(
                l10n.filterChooseAny,
                style: AppType.body.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final tag in widget.tags)
                FilterChip(
                  label: Text(tag.hidesNuts ? l10n.filterNoNuts : tag.name),
                  selected: _draft.tagIds.contains(tag.id),
                  onSelected: (selected) {
                    final next = [..._draft.tagIds];
                    if (selected) {
                      next.add(tag.id);
                    } else {
                      next.remove(tag.id);
                    }
                    _update(_draft.copyWith(tagIds: next));
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: SaveItButton(
                  label: l10n.actionClear,
                  variant: SaveItButtonVariant.secondary,
                  onPressed: () =>
                      _update(DiscoveryFilter(query: _draft.query)),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: SaveItButton(
                  label: count == null
                      ? l10n.filters
                      : l10n.actionShowResults(count),
                  onPressed: count == null
                      ? null
                      : () {
                          ref
                              .read(discoveryFilterProvider.notifier)
                              .apply(_draft);
                          Navigator.of(context).pop();
                        },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
