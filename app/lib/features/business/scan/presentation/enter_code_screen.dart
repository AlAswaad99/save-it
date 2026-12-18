import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/business/scan/application/pickup_attempt.dart';
import 'package:save_it/features/business/scan/domain/pickup_entry.dart';
import 'package:save_it/features/business/shared/presentation/business_chrome.dart';
import 'package:save_it/l10n/context_l10n.dart';

class EnterCodeScreen extends ConsumerStatefulWidget {
  const EnterCodeScreen({super.key});

  @override
  ConsumerState<EnterCodeScreen> createState() => _EnterCodeScreenState();
}

class _EnterCodeScreenState extends ConsumerState<EnterCodeScreen> {
  final _code = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit(String code) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final opened = await ref.read(pickupAttemptProvider.notifier).submit(code);
    if (!mounted) {
      return;
    }
    if (opened) {
      await context.push('/business/scan/result');
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = manualPickupCode(_code.text);
    return Scaffold(
      key: const Key('enter-pickup-code'),
      body: Column(
        children: [
          BusinessHeader(
            restaurantName: l10n.enterCodeTitle,
            onBack: () => context.pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text(l10n.enterCodeBody, style: AppType.body),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  key: const Key('pickup-code-field'),
                  controller: _code,
                  autofocus: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.characters,
                  textAlign: TextAlign.center,
                  style: AppType.title,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9 ]')),
                  ],
                  decoration: const InputDecoration(counterText: ''),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) {
                    if (code != null) {
                      unawaited(_submit(code));
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.enterCodeHelp,
                  style: AppType.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SaveItButton(
              key: const Key('pickup-code-confirm'),
              label: l10n.actionConfirmCode,
              isLoading: _busy,
              onPressed: code == null ? null : () => unawaited(_submit(code)),
            ),
          ),
        ],
      ),
    );
  }
}
