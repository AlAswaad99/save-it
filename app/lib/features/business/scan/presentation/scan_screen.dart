import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_offline_banner.dart';
import 'package:save_it/features/business/scan/application/pickup_attempt.dart';
import 'package:save_it/features/business/scan/data/pickup_scanner.dart';
import 'package:save_it/features/business/scan/domain/pickup_entry.dart';
import 'package:save_it/features/business/shared/presentation/business_chrome.dart';
import 'package:save_it/l10n/context_l10n.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  StreamSubscription<String>? _codes;
  late final Widget _preview;
  var _busy = false;
  var _torch = false;

  @override
  void initState() {
    super.initState();
    final scanner = ref.read(pickupScannerProvider);
    _preview = scanner.buildPreview();
    _codes = scanner.codes.listen(_onCode);
  }

  @override
  void dispose() {
    unawaited(_codes?.cancel());
    super.dispose();
  }

  void _onCode(String raw) {
    if (_busy) {
      return;
    }
    final payload = acceptedScanPayload(raw);
    if (payload == null) {
      return;
    }
    final online = ref.read(onlineProvider).asData?.value ?? true;
    if (!online) {
      return;
    }
    _setBusy(true);
    unawaited(_confirm(payload));
  }

  Future<void> _confirm(String payload) async {
    final opened = await ref
        .read(pickupAttemptProvider.notifier)
        .submit(payload);
    if (!mounted) {
      return;
    }
    if (opened) {
      await context.push('/business/scan/result');
    }
    _setBusy(false);
  }

  Future<void> _toggleTorch() async {
    final next = !_torch;
    await ref.read(pickupScannerProvider).setTorch(next);
    if (mounted) {
      setState(() => _torch = next);
    }
  }

  void _setBusy(bool value) {
    if (!mounted || _busy == value) {
      return;
    }
    setState(() => _busy = value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final online = ref.watch(onlineProvider).asData?.value ?? true;
    ref.listen(scanGateProvider, (_, _) => _setBusy(false));
    return KeyedSubtree(
      key: const Key('business-scan'),
      child: Column(
        children: [
          BusinessHeader(restaurantName: l10n.scanTitle),
          if (!online) SaveItOfflineBanner(message: l10n.bizOfflineBody),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _preview,
                const CustomPaint(
                  painter: _ScanFramePainter(),
                  child: SizedBox.expand(),
                ),
                Positioned(
                  top: AppSpacing.lg,
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  child: Text(
                    l10n.scanInstruction,
                    textAlign: TextAlign.center,
                    style: AppType.body.copyWith(color: AppColors.onPrimary),
                  ),
                ),
                Positioned(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: AppSpacing.lg,
                  child: Column(
                    children: [
                      Semantics(
                        button: true,
                        toggled: _torch,
                        label: l10n.torch,
                        child: IconButton(
                          key: const Key('scan-torch'),
                          onPressed: _toggleTorch,
                          icon: Icon(
                            _torch ? Icons.flashlight_on : Icons.flashlight_off,
                          ),
                          color: AppColors.textPrimary,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            minimumSize: const Size(
                              AppSpacing.minTouchTarget,
                              AppSpacing.minTouchTarget,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const Key('enter-code-instead'),
                          onPressed: () => context.push('/business/scan/code'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            foregroundColor: AppColors.textPrimary,
                            minimumSize: const Size(
                              double.infinity,
                              AppSpacing.minTouchTarget,
                            ),
                          ),
                          icon: const Icon(Icons.dialpad),
                          label: Text(l10n.actionEnterCodeInstead),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_busy)
                  const ColoredBox(
                    color: Color(0x801C1B19),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  const _ScanFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.onSuccess
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const length = 28.0;
    final frame = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width * 0.72,
      height: size.width * 0.72,
    );
    for (final corner in [
      (frame.topLeft, const Offset(1, 0), const Offset(0, 1)),
      (frame.topRight, const Offset(-1, 0), const Offset(0, 1)),
      (frame.bottomLeft, const Offset(1, 0), const Offset(0, -1)),
      (frame.bottomRight, const Offset(-1, 0), const Offset(0, -1)),
    ]) {
      final origin = corner.$1;
      canvas.drawLine(origin, origin + corner.$2 * length, paint);
      canvas.drawLine(origin, origin + corner.$3 * length, paint);
    }
    final guide = Paint()
      ..color = AppColors.onSuccess
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(frame.left + 16, frame.center.dy),
      Offset(frame.right - 16, frame.center.dy),
      guide,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
