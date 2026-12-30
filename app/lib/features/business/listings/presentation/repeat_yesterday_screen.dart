import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/core/errors/error_messages.dart';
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
import 'package:save_it/features/business/listings/application/yesterday_provider.dart';
import 'package:save_it/features/business/listings/data/supabase_repeat_yesterday_repository.dart';
import 'package:save_it/features/business/listings/domain/listing_form.dart';
import 'package:save_it/features/business/listings/domain/yesterday_copy.dart';
import 'package:save_it/l10n/context_l10n.dart';

class RepeatYesterdayScreen extends ConsumerStatefulWidget {
  const RepeatYesterdayScreen({super.key});

  @override
  ConsumerState<RepeatYesterdayScreen> createState() =>
      _RepeatYesterdayScreenState();
}

class _RepeatYesterdayScreenState extends ConsumerState<RepeatYesterdayScreen> {
  String? _publishError;
  bool _publishing = false;

  Future<void> _publish(List<YesterdayCopy> copies) async {
    setState(() {
      _publishing = true;
      _publishError = null;
    });
    try {
      await ref.read(repeatYesterdayRepositoryProvider).publishAll([
        for (final copy in copies) copy.id,
      ]);
      ref.invalidate(restaurantListingsProvider);
      if (mounted) {
        context.go('/business/listings');
      }
    } on AppException catch (failure) {
      if (mounted) {
        setState(() {
          _publishError = messageForCode(
            context.l10n,
            failure.code,
            detail: failure.detail,
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() => _publishing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(yesterdayCopiesProvider, (_, next) {
      if (next.asData?.value.isNotEmpty == true) {
        ref.invalidate(restaurantListingsProvider);
      }
    });
    final copies = ref.watch(yesterdayCopiesProvider);

    final l10n = context.l10n;
    return Scaffold(
      key: const Key('repeat-yesterday'),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(l10n.repeatYesterdayTitle),
      ),
      body: copies.when(
        loading: () => const SaveItLoadingState(),
        error: (error, stack) => Center(
          child: SaveItErrorState(
            title: l10n.galleryErrorTitle,
            message: l10n.repeatYesterdayError,
            onRetry: () => ref.invalidate(yesterdayCopiesProvider),
          ),
        ),
        data: (rows) => ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            if (rows.isEmpty) ...[
              SaveItEmptyState(
                title: l10n.repeatYesterdayEmptyTitle,
                message: l10n.repeatYesterdayEmptyBody,
              ),
              SaveItButton(
                label: l10n.actionAddListing,
                onPressed: () =>
                    context.pushReplacement('/business/listings/new'),
              ),
            ] else ...[
              SaveItCard(
                child: Text(
                  l10n.repeatYesterdayBanner(rows.length),
                  style: AppType.body,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final copy in rows) ...[
                SaveItCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(copy.name, style: AppType.headline),
                            Text(
                              formatFils(copy.discountedFils),
                              style: AppType.label.copyWith(
                                color: AppColors.accentText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SaveItBadge(kind: SaveItBadgeKind.draft),
                      TextButton(
                        onPressed: () async {
                          final changed = await context.push<bool>(
                            '/business/listings/${copy.id}',
                          );
                          if (mounted && changed == true) {
                            ref.invalidate(yesterdayCopiesProvider);
                          }
                        },
                        child: Text(l10n.actionEdit),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (_publishError != null) ...[
                Text(
                  _publishError!,
                  style: AppType.caption.copyWith(color: AppColors.error),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              SaveItButton(
                label: l10n.actionPublishAll(rows.length),
                onPressed: _publishing ? null : () => _publish(rows),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
