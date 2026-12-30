import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:save_it/core/router/app_router.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/features/auth/data/auth_events.dart';
import 'package:save_it/features/auth/data/public_settings.dart';
import 'package:save_it/features/business/account/data/restaurant_account.dart';
import 'package:save_it/features/business/reports/data/payout_reports.dart';
import 'package:save_it/features/business/reports/domain/payout_report.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';
import 'package:save_it/features/business/today/domain/today_summary.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/search_origin.dart';
import 'package:save_it/features/onboarding/data/walkthrough_store.dart';
import 'package:save_it/features/onboarding/presentation/splash_screen.dart';
import 'package:save_it/features/profile/data/external_links.dart';
import 'package:save_it/main.dart';

import '../fakes/external_links_fakes.dart';
import '../fakes/origin_store_fakes.dart';
import '../fakes/public_settings_fakes.dart';
import '../fakes/walkthrough_store_fakes.dart';

class _Auth extends IdleAuthEvents {
  var fail = false;
  var calls = 0;
  @override
  Future<AppSession?> restore() async =>
      const AppSession.restaurant(restaurantTermsAccepted: true);
  @override
  Future<void> signOut() async {
    calls++;
    if (fail) throw StateError('offline');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final files = <String>[];
  final links = MemoryExternalLinks();
  late _Auth auth;
  var offline = false;

  test(
    'share plugin receives the original file, MIME type and tablet anchor',
    () async {
      final cache = await Directory.systemTemp.createTemp(
        'save-it-share-test-',
      );
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
      const shareChannel = MethodChannel('dev.fluttercommunity.plus/share');
      final container = ProviderContainer.test();
      addTearDown(() async {
        messenger.setMockMethodCallHandler(pathChannel, null);
        messenger.setMockMethodCallHandler(shareChannel, null);
        await cache.delete(recursive: true);
      });
      messenger.setMockMethodCallHandler(
        pathChannel,
        (call) async => cache.path,
      );
      final calls = <Map<Object?, Object?>>[];
      messenger.setMockMethodCallHandler(shareChannel, (call) async {
        calls.add(call.arguments as Map<Object?, Object?>);
        return 'activity';
      });
      for (final format in ReportFormat.values) {
        final bytes = Uint8List.fromList([0, 255, format.index]);
        await container.read(shareReportProvider)(
          bytes,
          '2026-12',
          format,
          const Rect.fromLTWH(10, 20, 130, 48),
        );
        final args = calls.last;
        final file = File((args['paths']! as List<Object?>).single! as String);
        expect(file.path, endsWith('Save-It-2026-12.${format.name}'));
        expect(await file.readAsBytes(), bytes);
        expect(args['mimeTypes'], [format.mime]);
        expect(args['originWidth'], 130);
        expect(args['originHeight'], 48);
      }
      expect(calls, hasLength(2));
    },
  );

  Future<void> open(WidgetTester tester) async {
    files.clear();
    auth = _Auth();
    offline = false;
    final origin = MemoryOriginStore()
      ..origin = SearchOrigin(
        latitude: 24.4,
        longitude: 54.3,
        isGps: false,
        fixedAt: DateTime.utc(2026, 11, 23),
        areaName: 'Corniche',
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authEventsProvider.overrideWithValue(auth),
          externalLinksProvider.overrideWithValue(links),
          walkthroughStoreProvider.overrideWithValue(
            MemoryWalkthroughStore(seen: true),
          ),
          originStoreProvider.overrideWithValue(origin),
          publicSettingsProvider.overrideWithValue(
            const FixedPublicSettings('help@example.org'),
          ),
          businessHomeProvider.overrideWith(
            (ref) async => BusinessHome(
              restaurantName: 'Test Kitchen',
              summary: TodaySummary(
                status: 'active',
                supportEmail: 'help@example.org',
                date: DateTime.utc(2027, 1, 1),
                windowStart: null,
                windowEnd: null,
                liveListings: 0,
                itemsLeft: 0,
                reserved: 0,
                collected: 0,
              ),
            ),
          ),
          restaurantAccountProvider.overrideWith(
            (ref) async => RestaurantAccount.fromJson({
              'name': 'Test Kitchen',
              'address': 'Corniche',
              'phone': '+971501234567',
              'login_email': 'chef@example.org',
              'opening_hours': [
                for (var i = 0; i < 7; i++)
                  {
                    'weekday': i,
                    'is_closed': i == 0,
                    'opens_at': '09:00:00',
                    'closes_at': '01:00:00',
                  },
              ],
            }),
          ),
          payoutReportProvider.overrideWith((ref, month) async {
            final empty = month == '2027-01';
            return PayoutReport.fromJson({
              'orders': empty ? 0 : 2,
              'sales': empty ? '0.00' : '21.06',
              'commission': empty ? '0.00' : '3.21',
              'due': empty ? '0.00' : '17.85',
              'rows': empty
                  ? <Map<String, dynamic>>[]
                  : [
                      {
                        'code': 'BBBB22',
                        'total': '10.04',
                        'collected_at': '2026-12-01 00:00:00',
                      },
                      {
                        'code': 'CCCC22',
                        'total': '11.02',
                        'collected_at': '2026-12-31 23:59:59',
                      },
                    ],
            });
          }),
          downloadReportProvider.overrideWithValue((month, format) async {
            if (offline) throw StateError('offline');
            return Uint8List.fromList([255, format.index]);
          }),
          shareReportProvider.overrideWithValue((
            bytes,
            month,
            format,
            origin,
          ) async {
            expect(bytes, [255, format.index]);
            expect(origin.isEmpty, isFalse);
            files.add('$month.${format.name}');
          }),
        ],
        child: const SaveItApp(),
      ),
    );
    await tester.pump();
    await tester.pump(SplashScreen.hold);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  test(
    'binary PDF and UTF-8 BOM survive download, errors never become files',
    () {
      for (final format in ReportFormat.values) {
        final bytes = format == ReportFormat.pdf
            ? [37, 80, 68, 70, 255]
            : [239, 187, 191, 65];
        expect(
          reportBytes(
            http.Response.bytes(
              bytes,
              200,
              headers: {'content-type': '${format.mime}; charset=utf-8'},
            ),
            format,
          ),
          bytes,
        );
        expect(
          () => reportBytes(http.Response('denied', 403), format),
          throwsFormatException,
        );
        expect(
          () => reportBytes(http.Response('html', 200), format),
          throwsFormatException,
        );
      }
    },
  );

  testWidgets('Dubai month, year boundary, sales rows and file sharing', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Reports'));
    expect(find.text('January 2027'), findsOneWidget);
    expect(find.text('No orders were collected this month.'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.chevron_right),
          )
          .onPressed,
      isNull,
    );
    await tap(tester, find.byIcon(Icons.chevron_left));
    expect(find.text('December 2026'), findsOneWidget);
    for (final amount in ['21.06', '3.21', '17.85']) {
      expect(find.text('AED $amount'), findsOneWidget);
    }
    expect(find.text('Download report'), findsOneWidget);
    expect(find.text('Download PDF'), findsNothing);
    expect(find.text('Download CSV'), findsNothing);
    await tap(tester, find.text('Download report'));
    expect(find.widgetWithText(FilledButton, 'Download PDF'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Download CSV'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(files, isEmpty);
    await tap(tester, find.text('Download report'));
    await tap(tester, find.text('Download PDF'));
    await tap(tester, find.text('Download report'));
    await tap(tester, find.text('Download CSV'));
    expect(files, ['2026-12.pdf', '2026-12.csv']);
    await tester.ensureVisible(find.textContaining('BBBB22'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.textContaining('CCCC22')).dy,
      lessThan(tester.getTopLeft(find.textContaining('BBBB22')).dy),
    );
    await tap(tester, find.byIcon(Icons.chevron_right));
    expect(find.text('January 2027'), findsOneWidget);
  });

  testWidgets('download error allows retry', (tester) async {
    await open(tester);
    await tap(tester, find.text('Reports'));
    offline = true;
    await tap(tester, find.text('Download report'));
    await tap(tester, find.text('Download PDF'));
    expect(files, isEmpty);
    expect(find.textContaining('Could not share'), findsOneWidget);
    offline = false;
    await tap(tester, find.text('Download report'));
    await tap(tester, find.text('Download PDF'));
    expect(files, ['2027-01.pdf']);
  });

  testWidgets(
    'read-only account, grouped hours, support and logout to guest Explore',
    (tester) async {
      await open(tester);
      await tap(tester, find.byIcon(Icons.person_outline));
      for (final text in [
        'Restaurant account',
        'chef@example.org',
        '+971501234567',
        'Corniche',
        'Mon to Sat',
        '09:00 to 01:00',
        'Sun',
        'Closed',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      await tap(tester, find.text('help@example.org'));
      expect(links.mailed, 'help@example.org');
      await tester.scrollUntilVisible(
        find.text('Terms and Conditions'),
        200,
        scrollable: find.byType(Scrollable),
      );
      await tap(tester, find.text('Terms and Conditions'));
      expect(find.text('Part A: General Terms (All Users).'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(const Key('business-account'))),
        listen: false,
      );
      auth.fail = true;
      await tap(tester, find.text('Log out'));
      expect(container.read(appSessionProvider).role, AppRole.restaurant);
      auth.fail = false;
      await tap(tester, find.text('Log out'));
      expect(auth.calls, 2);
      expect(container.read(appSessionProvider).role, AppRole.guest);
      final router = container.read(appRouterProvider);
      expect(router.routeInformationProvider.value.uri.path, '/explore');
      expect(router.canPop(), isFalse);
    },
  );
}
