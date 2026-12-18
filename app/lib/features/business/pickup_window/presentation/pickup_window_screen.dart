import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/core/errors/error_messages.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/dubai_time.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/core/widgets/save_it_card.dart';
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/core/widgets/save_it_loading_state.dart';
import 'package:save_it/features/business/pickup_window/application/pickup_window_provider.dart';
import 'package:save_it/features/business/pickup_window/data/supabase_pickup_window_repository.dart';
import 'package:save_it/features/business/pickup_window/domain/pickup_times.dart';
import 'package:save_it/features/business/pickup_window/domain/pickup_window_repository.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';
import 'package:save_it/l10n/context_l10n.dart';

class PickupWindowScreen extends ConsumerWidget {
  const PickupWindowScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(pickupWindowProvider);
    final l10n = context.l10n;
    return Scaffold(
      key: const Key('pickup-window'),
      appBar: AppBar(
        backgroundColor: AppColors.textPrimary,
        foregroundColor: AppColors.onPrimary,
        title: Text(l10n.pickupWindowTitle),
      ),
      body: draft.when(
        loading: () => const SaveItLoadingState(),
        error: (error, stack) => Center(
          child: SaveItErrorState(
            title: l10n.galleryErrorTitle,
            message: l10n.businessHomeError,
            onRetry: () => ref.invalidate(pickupWindowProvider),
          ),
        ),
        data: (value) => _PickupForm(draft: value),
      ),
    );
  }
}

class _PickupForm extends ConsumerStatefulWidget {
  const _PickupForm({required this.draft});

  final PickupWindowDraft draft;

  @override
  ConsumerState<_PickupForm> createState() => _PickupFormState();
}

class _PickupFormState extends ConsumerState<_PickupForm> {
  ClockTime? _start;
  ClockTime? _end;
  String? _error;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final starts = widget.draft.range.starts();
    final start = widget.draft.start;
    if (start != null && starts.contains(start)) {
      _start = start;
      final ends = widget.draft.range.endsAfter(start);
      if (widget.draft.end != null && ends.contains(widget.draft.end)) {
        _end = widget.draft.end;
      }
    }
  }

  Future<void> _pick({
    required String title,
    required List<ClockTime> times,
    required ValueChanged<ClockTime> onSelected,
  }) async {
    final selected = await showModalBottomSheet<ClockTime>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: 360,
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(title, style: AppType.headline),
                ),
                for (final time in times)
                  ListTile(
                    title: Text(time.label),
                    onTap: () => Navigator.of(context).pop(time),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (selected != null) {
      onSelected(selected);
    }
  }

  Future<void> _save() async {
    final start = _start;
    final end = _end;
    if (start == null || end == null) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(pickupWindowRepositoryProvider).save(start, end);
      if (!mounted) {
        return;
      }
      ref.invalidate(businessHomeProvider);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/business/today');
      }
    } on AppException catch (error) {
      if (mounted) {
        setState(() {
          _error = messageForCode(
            context.l10n,
            error.code,
            detail: error.detail,
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final range = widget.draft.range;
    final starts = range.starts();
    final ends = _start == null
        ? const <ClockTime>[]
        : range.endsAfter(_start!);
    final blocked = starts.isEmpty;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          l10n.pickupWindowToday(formatDubaiDate(widget.draft.date)),
          style: AppType.headline,
        ),
        const SizedBox(height: AppSpacing.md),
        SaveItCard(
          child: Column(
            children: [
              _HintRow(
                icon: Icons.storefront_outlined,
                label: l10n.pickupOpenLabel,
                value:
                    range.closed || range.opens == null || range.closes == null
                    ? l10n.pickupClosedToday
                    : l10n.todayWindowRange(
                        range.opens!.label,
                        range.closes!.label,
                      ),
              ),
              const Divider(),
              _HintRow(
                icon: Icons.schedule,
                label: l10n.pickupAllowedLabel,
                value: l10n.todayWindowRange(
                  range.earliest.label,
                  range.latest.label,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _TimeField(
                label: l10n.pickupStartLabel,
                value: _start?.label,
                onTap: blocked
                    ? null
                    : () => _pick(
                        title: l10n.pickupStartLabel,
                        times: starts,
                        onSelected: (time) => setState(() {
                          _start = time;
                          _end = null;
                          _error = null;
                        }),
                      ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _TimeField(
                label: l10n.pickupEndLabel,
                value: _end?.label,
                onTap: _start == null
                    ? null
                    : () => _pick(
                        title: l10n.pickupEndLabel,
                        times: ends,
                        onSelected: (time) => setState(() {
                          _end = time;
                          _error = null;
                        }),
                      ),
              ),
            ),
          ],
        ),
        if (blocked || _error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _error ?? l10n.errorSi010,
            key: const Key('pickup-window-error'),
            style: AppType.caption.copyWith(color: AppColors.error),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Text(l10n.pickupWindowHint, style: AppType.caption),
        const SizedBox(height: AppSpacing.lg),
        SaveItButton(
          label: l10n.actionSave,
          isLoading: _saving,
          onPressed: _start != null && _end != null && !_saving ? _save : null,
        ),
      ],
    );
  }
}

class _HintRow extends StatelessWidget {
  const _HintRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: Text(label, style: AppType.body)),
        Text(value, style: AppType.label),
      ],
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: AppColors.surface,
          ),
          child: Text(value ?? '–'),
        ),
      ),
    );
  }
}
