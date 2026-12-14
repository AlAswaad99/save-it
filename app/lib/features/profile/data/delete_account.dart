import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Calls the `delete-account` Edge Function.
///
/// A reserved order comes back as that order's id. Anything else is deleted.
abstract class DeleteAccountGateway {
  Future<String?> deleteAccount();
}

class SupabaseDeleteAccountGateway implements DeleteAccountGateway {
  SupabaseDeleteAccountGateway(this._ref);

  final Ref _ref;

  @override
  Future<String?> deleteAccount() async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    try {
      await client.functions.invoke('delete-account');
      return null;
    } on FunctionException catch (error) {
      final blocked = blockedOrderId(error.details);
      if (blocked != null) {
        return blocked;
      }
      final code = errorCode(error.details) ?? 'SI001';
      throw AppException(code);
    }
  }
}

/// The reserved order id when the function answered SI060.
String? blockedOrderId(Object? body) {
  if (errorCode(body) != 'SI060') {
    return null;
  }
  if (body is! Map) {
    return null;
  }
  final detail = body['detail'];
  if (detail is Map && detail['order_id'] is String) {
    return detail['order_id'] as String;
  }
  return null;
}

String? errorCode(Object? body) {
  if (body is Map && body['error'] is String) {
    return body['error'] as String;
  }
  return null;
}

final deleteAccountGatewayProvider = Provider<DeleteAccountGateway>(
  SupabaseDeleteAccountGateway.new,
);
