import 'package:save_it/features/orders/domain/pickup_pass.dart';

final _scanPayload = RegExp(r'^saveit:v1:[0-9a-fA-F]{32}$');

/// The whole QR string when it is `saveit:v1:` plus a 32-character token.
///
/// Anything else, including the six-character code, is ignored so the camera
/// keeps looking.
String? acceptedScanPayload(String raw) {
  final trimmed = raw.trim();
  if (!_scanPayload.hasMatch(trimmed)) {
    return null;
  }
  return trimmed;
}

/// The six-character code staff type. Spaces are removed and case is ignored.
String? manualPickupCode(String raw) {
  final compact = raw.replaceAll(RegExp(r'\s+'), '').toUpperCase();
  if (!isSafeOrderCode(compact)) {
    return null;
  }
  return compact;
}
