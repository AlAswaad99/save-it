import 'dart:convert';

import 'package:save_it/core/errors/app_exception.dart';

/// A successful `reserve_order` result.
class Reservation {
  const Reservation({
    required this.orderId,
    required this.code,
    required this.total,
    required this.windowStart,
    required this.windowEnd,
    this.pickupToken = '',
  });

  final String orderId;
  final String code;
  final double total;
  final DateTime windowStart;
  final DateTime windowEnd;

  /// Hex secret for the QR. Empty when this device never received one.
  final String pickupToken;

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      orderId: json['order_id'] as String,
      code: (json['code'] as String).trim(),
      total: (json['total'] as num).toDouble(),
      windowStart: DateTime.parse(json['window_start'] as String),
      windowEnd: DateTime.parse(json['window_end'] as String),
      pickupToken: json['pickup_token'] as String? ?? '',
    );
  }
}

/// The listing named by SI005 or SI006.
class StockIssue {
  const StockIssue({required this.listingId, required this.available});

  final String listingId;

  /// Pieces still free. Zero when the listing is no longer available.
  final int available;
}

/// What the confirm screen does with a `reserve_order` call.
sealed class ReserveOutcome {
  const ReserveOutcome();
}

class ReserveSuccess extends ReserveOutcome {
  const ReserveSuccess(this.reservation);

  final Reservation reservation;
}

class ReserveStockChanged extends ReserveOutcome {
  const ReserveStockChanged(this.issue);

  final StockIssue issue;
}

class ReserveRejected extends ReserveOutcome {
  const ReserveRejected(this.code, {this.detail, this.supportEmail});

  final String code;
  final String? detail;
  final String? supportEmail;
}

/// Maps an `SIxxx` failure onto the confirm-screen outcomes.
ReserveOutcome outcomeFromException(AppException error) {
  final data = _detail(error.detail);
  if (error.code == 'SI005' || error.code == 'SI006') {
    final listingId = data?['listing_id'];
    if (listingId is String && listingId.isNotEmpty) {
      final available = data?['available'];
      return ReserveStockChanged(
        StockIssue(
          listingId: listingId,
          available: available is num ? available.toInt() : 0,
        ),
      );
    }
  }
  final email = data?['support_email'];
  return ReserveRejected(
    error.code,
    detail: error.detail,
    supportEmail: email is String && email.isNotEmpty ? email : null,
  );
}

Map<String, dynamic>? _detail(String? detail) {
  if (detail == null || detail.isEmpty) {
    return null;
  }
  try {
    final decoded = jsonDecode(detail);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
  } on FormatException {
    return null;
  }
  return null;
}
