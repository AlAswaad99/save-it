import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/features/profile/data/account_directory.dart';
import 'package:save_it/features/profile/data/delete_account.dart';
import 'package:save_it/features/profile/domain/account_profile.dart';
import 'package:save_it/features/profile/presentation/profile_screen.dart';
import 'package:save_it/l10n/app_localizations.dart';

import '../fakes/account_directory_fakes.dart';

void main() {
  test('SI060 carries the reserved order id', () {
    expect(
      blockedOrderId({
        'error': 'SI060',
        'detail': {'order_id': 'order-1'},
      }),
      'order-1',
    );
    expect(blockedOrderId({'error': 'SI001'}), isNull);
    expect(errorCode({'error': 'SI001'}), 'SI001');
  });

  testWidgets('closing the confirmation does not delete the account', (
    tester,
  ) async {
    final gateway = ScriptedDelete();
    await _pump(tester, gateway);
    await tester.ensureVisible(find.byKey(const Key('delete-account')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-account')));
    await tester.pumpAndSettle();
    expect(find.text('Delete your account?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('delete-account-close')));
    await tester.pumpAndSettle();
    expect(gateway.calls, 0);
    expect(find.byKey(const Key('delete-account')), findsOneWidget);
  });

  testWidgets('a confirmed delete signs out to Explore', (tester) async {
    final gateway = ScriptedDelete();
    await _pump(tester, gateway);
    await tester.ensureVisible(find.byKey(const Key('delete-account')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-account')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-account-confirm')));
    await tester.pumpAndSettle();
    expect(gateway.calls, 1);
    expect(find.text('Explore home'), findsOneWidget);
  });

  testWidgets('an active order offers View order', (tester) async {
    final gateway = ScriptedDelete()..blocked = 'order-9';
    await _pump(tester, gateway);
    await tester.ensureVisible(find.byKey(const Key('delete-account')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-account')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-account-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('You have an active order.'), findsOneWidget);
    expect(
      find.text(
        "You can delete your account after it's collected or the pickup window ends.",
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('delete-blocked-view')));
    await tester.pumpAndSettle();
    expect(find.text('order-9'), findsOneWidget);
  });
}

class ScriptedDelete implements DeleteAccountGateway {
  String? blocked;
  int calls = 0;

  @override
  Future<String?> deleteAccount() async {
    calls += 1;
    return blocked;
  }
}

Future<void> _pump(WidgetTester tester, DeleteAccountGateway gateway) async {
  final router = GoRouter(
    initialLocation: '/profile',
    routes: [
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/explore',
        builder: (context, state) => const Text('Explore home'),
      ),
      GoRoute(
        path: '/orders/:id',
        builder: (context, state) => Text(state.pathParameters['id'] ?? ''),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        accountDirectoryProvider.overrideWithValue(
          MemoryAccountDirectory(
            const AccountProfile(
              fullName: 'Sara Ahmed',
              email: 'sara@example.com',
              phone: '+971501234567',
              supportEmail: 'contact@arisehub.org',
            ),
          ),
        ),
        deleteAccountGatewayProvider.overrideWithValue(gateway),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  final context = tester.element(find.byType(ProfileScreen));
  ProviderScope.containerOf(context)
      .read(appSessionProvider.notifier)
      .signedInCustomer(profileComplete: true);
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(find.byKey(const Key('delete-account')), 200);
}
