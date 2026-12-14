import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Widget tests have no camera plugin. The real app uses [MobilePickupScanner].
bool get hideCameraInTests =>
    !kIsWeb && Platform.environment['FLUTTER_TEST'] == 'true';

abstract class PickupScanner {
  Stream<String> get codes;

  Future<void> setTorch(bool enabled);

  Widget buildPreview();

  void dispose();
}

class MobilePickupScanner implements PickupScanner {
  MobilePickupScanner() : _controller = MobileScannerController();

  final MobileScannerController _controller;
  final _codes = StreamController<String>.broadcast();
  var _torch = false;

  @override
  Stream<String> get codes => _codes.stream;

  @override
  Future<void> setTorch(bool enabled) async {
    if (_torch == enabled) {
      return;
    }
    await _controller.toggleTorch();
    _torch = enabled;
  }

  @override
  Widget buildPreview() {
    return MobileScanner(
      controller: _controller,
      onDetect: (capture) {
        for (final barcode in capture.barcodes) {
          final value = barcode.rawValue;
          if (value != null && !_codes.isClosed) {
            _codes.add(value);
          }
        }
      },
      errorBuilder: (context, error) {
        return const ColoredBox(
          key: Key('scan-preview-unavailable'),
          color: Color(0xFF2B2926),
        );
      },
    );
  }

  @override
  void dispose() {
    unawaited(_codes.close());
    unawaited(_controller.dispose());
  }
}

/// Feeds codes without a camera. Tests call [emit].
class ScriptedPickupScanner implements PickupScanner {
  final _codes = StreamController<String>.broadcast();
  var torchOn = false;

  void emit(String value) {
    if (!_codes.isClosed) {
      _codes.add(value);
    }
  }

  @override
  Stream<String> get codes => _codes.stream;

  @override
  Future<void> setTorch(bool enabled) async {
    torchOn = enabled;
  }

  @override
  Widget buildPreview() {
    return const ColoredBox(key: Key('scan-preview'), color: Color(0xFF2B2926));
  }

  @override
  void dispose() {
    unawaited(_codes.close());
  }
}

final pickupScannerProvider = Provider<PickupScanner>((ref) {
  final scanner = hideCameraInTests
      ? ScriptedPickupScanner()
      : MobilePickupScanner();
  ref.onDispose(scanner.dispose);
  return scanner;
});
