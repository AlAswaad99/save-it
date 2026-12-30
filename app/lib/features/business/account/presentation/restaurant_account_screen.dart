import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_card.dart';
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/core/widgets/save_it_loading_state.dart';
import 'package:save_it/features/auth/data/public_settings.dart';
import 'package:save_it/features/business/account/data/restaurant_account.dart';
import 'package:save_it/features/business/shared/presentation/business_chrome.dart';
import 'package:save_it/features/profile/data/external_links.dart';
import 'package:save_it/l10n/context_l10n.dart';

class RestaurantAccountScreen extends ConsumerStatefulWidget {
  const RestaurantAccountScreen({super.key});

  @override
  ConsumerState<RestaurantAccountScreen> createState() =>
      _RestaurantAccountScreenState();
}

class _RestaurantAccountScreenState
    extends ConsumerState<RestaurantAccountScreen> {
  bool _busy = false;

  Future<void> _logout() async {
    if (_busy) return;
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(appSessionProvider.notifier).signOut();
      // The auth listener may have already redirected away from this screen.
      router.go('/explore');
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.accountLogoutError)));
    }
  }

  Future<void> _mail(String email) async {
    try {
      if (await ref.read(externalLinksProvider).openMail(email)) return;
    } catch (_) {
      // The address remains visible on devices without a mail app.
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.accountMailError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final account = ref.watch(restaurantAccountProvider);
    final support = ref.watch(supportEmailProvider);
    return Scaffold(
      key: const Key('business-account'),
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          BusinessHeader(
            restaurantName: l10n.restaurantAccountTitle,
            onBack: () => context.canPop()
                ? context.pop()
                : context.go('/business/today'),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                account.when(
                  loading: () => const SaveItLoadingState(),
                  error: (_, _) => SaveItErrorState(
                    title: l10n.galleryErrorTitle,
                    message: l10n.accountLoadError,
                    onRetry: () => ref.invalidate(restaurantAccountProvider),
                  ),
                  data: (value) {
                    final initials = value.name
                        .trim()
                        .split(RegExp(r'\s+'))
                        .where((part) => part.isNotEmpty)
                        .take(2)
                        .map((part) => part.characters.first)
                        .join()
                        .toUpperCase();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 25,
                              backgroundColor: AppColors.onSuccess,
                              foregroundColor: AppColors.success,
                              child: Text(initials, style: AppType.headline),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 3,
                              child: Text(value.name, style: AppType.headline),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: AppColors.onNeutral,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.lock_outline,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            l10n.accountReadOnly.toUpperCase(),
                                            style: AppType.caption.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SaveItCard(
                          child: Column(
                            children: [
                              _line(l10n.accountAddress, value.address ?? '—'),
                              _line(
                                l10n.accountManagerPhone,
                                value.phone ?? '—',
                              ),
                              _line(l10n.accountManagerEmail, value.email),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SaveItCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.accountOpeningHours.toUpperCase(),
                                style: AppType.caption.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ..._hours(value),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.onSuccess,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.accountContact, style: AppType.body),
                              support.when(
                                loading: () => const LinearProgressIndicator(),
                                error: (_, _) => TextButton(
                                  onPressed: () =>
                                      ref.invalidate(supportEmailProvider),
                                  child: Text(l10n.errorRetry),
                                ),
                                data: (email) => TextButton(
                                  onPressed: () => _mail(email),
                                  child: Text(
                                    email,
                                    style: AppType.label.copyWith(
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SaveItCard(
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      children: [
                        ListTile(
                          title: Text(l10n.termsLink),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/legal/terms'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          title: Text(l10n.privacyLink),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/legal/privacy'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.all(16),
        child: OutlinedButton.icon(
          onPressed: _busy ? null : _logout,
          icon: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.logout),
          label: Text(l10n.actionLogOut),
        ),
      ),
    );
  }

  Iterable<Widget> _hours(RestaurantAccount account) sync* {
    final l10n = context.l10n;
    final names = DateFormat.E('en').dateSymbols.SHORTWEEKDAYS;
    final hours = account.hours;
    for (var first = 1; first <= 7;) {
      var last = first;
      final slot = hours[first % 7];
      while (last < 7 &&
          hours.containsKey(first % 7) == hours.containsKey((last + 1) % 7) &&
          hours[(last + 1) % 7] == slot) {
        last++;
      }
      final label = first == last
          ? names[first % 7]
          : l10n.accountHoursRange(names[first % 7], names[last % 7]);
      final value = !hours.containsKey(first % 7)
          ? '—'
          : slot == null
          ? l10n.windowClosed
          : l10n.accountHoursRange(slot.open, slot.close);
      yield _line(label, value);
      first = last + 1;
    }
  }

  Widget _line(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppType.body.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: Text(value, style: AppType.body, textAlign: TextAlign.end),
        ),
      ],
    ),
  );
}
