import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/dubai_time.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/core/widgets/save_it_card.dart';
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/core/widgets/save_it_loading_state.dart';
import 'package:save_it/features/business/shared/presentation/business_chrome.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';
import 'package:save_it/features/business/today/domain/today_summary.dart';
import 'package:save_it/features/profile/data/external_links.dart';
import 'package:save_it/l10n/context_l10n.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(businessHomeProvider);
    final l10n = context.l10n;
    return KeyedSubtree(
      key: const Key('business-today'),
      child: home.when(
        loading: () => const Column(
          children: [
            BusinessHeader(restaurantName: ''),
            Expanded(child: SaveItLoadingState()),
          ],
        ),
        error: (error, stack) => Column(
          children: [
            const BusinessHeader(restaurantName: ''),
            Expanded(
              child: Center(
                child: SaveItErrorState(
                  title: l10n.galleryErrorTitle,
                  message: l10n.businessHomeError,
                  onRetry: () => ref.invalidate(businessHomeProvider),
                ),
              ),
            ),
          ],
        ),
        data: (value) => _TodayBody(home: value),
      ),
    );
  }
}

class _TodayBody extends StatelessWidget {
  const _TodayBody({required this.home});

  final BusinessHome home;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = home.summary;
    final paused = summary.suspended;
    return Column(
      children: [
        BusinessHeader(restaurantName: home.restaurantName),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(l10n.tabToday, style: AppType.display),
              Text(
                formatDubaiDate(summary.date),
                style: AppType.body.copyWith(color: AppColors.textSecondary),
              ),
              if (paused) ...[
                const SizedBox(height: AppSpacing.md),
                _PausedBanner(email: summary.supportEmail),
              ] else if (summary.cancellationWarning) ...[
                const SizedBox(height: AppSpacing.md),
                const _CancellationWarning(),
              ],
              const SizedBox(height: AppSpacing.md),
              if (summary.windowSet)
                _WindowCard(
                  start: summary.windowStart!,
                  end: summary.windowEnd!,
                  paused: paused,
                )
              else
                const _WindowMissingCard(),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _CountCard(
                      value: summary.liveListings,
                      label: l10n.todayLiveListings,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _CountCard(
                      value: summary.itemsLeft,
                      label: l10n.todayItemsLeft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _CountCard(
                      value: summary.reserved,
                      label: l10n.todayReservedOrders,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _CountCard(
                      value: summary.collected,
                      label: l10n.todayCollected,
                    ),
                  ),
                ],
              ),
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
            ],
          ),
        ),
      ],
    );
  }
}

class _WindowCard extends StatelessWidget {
  const _WindowCard({
    required this.start,
    required this.end,
    required this.paused,
  });

  final DateTime start;
  final DateTime end;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SaveItCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.todayPickupWindow,
                  style: AppType.caption.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (!paused)
                TextButton.icon(
                  onPressed: () => context.push('/business/pickup-window'),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l10n.actionEdit),
                ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.schedule, color: AppColors.primaryText),
              const SizedBox(width: AppSpacing.xs),
              Text(
                l10n.todayWindowRange(
                  formatDubaiTime(start),
                  formatDubaiTime(end),
                ),
                style: AppType.title,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            paused ? l10n.todayWindowPaused : l10n.todayWindowShared,
            style: AppType.caption,
          ),
        ],
      ),
    );
  }
}

class _PausedBanner extends ConsumerWidget {
  const _PausedBanner({required this.email});

  final String email;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SaveItCard(
      key: const Key('business-paused'),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(l10n.pausedBannerBody, style: AppType.body),
          if (email.isNotEmpty)
            GestureDetector(
              onTap: () => ref.read(externalLinksProvider).openMail(email),
              child: Text(
                email,
                style: AppType.body.copyWith(
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CancellationWarning extends StatelessWidget {
  const _CancellationWarning();

  @override
  Widget build(BuildContext context) {
    return SaveItCard(
      key: const Key('cancellation-warning'),
      child: Text(context.l10n.cancellationWarningBody, style: AppType.body),
    );
  }
}

class _WindowMissingCard extends StatelessWidget {
  const _WindowMissingCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.primary),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event_outlined, color: AppColors.primaryText),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.todayWindowMissingTitle,
                    style: AppType.headline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.todayWindowMissingBody, style: AppType.caption),
            const SizedBox(height: AppSpacing.md),
            SaveItButton(
              label: l10n.actionSetPickupWindow,
              onPressed: () => context.push('/business/pickup-window'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SaveItCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value', style: AppType.display),
          Text(label, style: AppType.caption),
        ],
      ),
    );
  }
}
