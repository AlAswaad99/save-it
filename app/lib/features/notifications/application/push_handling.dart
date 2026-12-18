import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/log/file_log.dart';
import 'package:save_it/features/notifications/domain/push_route.dart';

const ordersChannelId = 'orders';
const ordersChannelName = 'Orders';

Future<void>? _starting;

/// Shows a push while the app is open, and opens its route when it is tapped.
///
/// Does nothing until Firebase is initialised, so widget tests stay quiet.
Future<void> startPushHandling(GoRouter router) {
  if (!_firebaseReady()) {
    return Future<void>.value();
  }
  return _starting ??= _start(router);
}

bool _firebaseReady() {
  try {
    return Firebase.apps.isNotEmpty;
  } catch (_) {
    return false;
  }
}

Future<void> _start(GoRouter router) async {
  try {
    final notifications = FlutterLocalNotificationsPlugin();
    await notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        _open(router, pushRoute(response.payload));
      },
    );
    await notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            ordersChannelId,
            ordersChannelName,
            description: 'Order updates',
            importance: Importance.high,
          ),
        );

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: false,
          badge: false,
          sound: false,
        );

    FirebaseMessaging.onMessage.listen((message) {
      _show(notifications, message);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _open(router, pushRouteFromData(message.data));
    });

    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      _open(router, pushRouteFromData(initial.data));
    }

    final launch = await notifications.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _open(router, pushRoute(launch?.notificationResponse?.payload));
    }
  } catch (error) {
    FileLog.record('push $error');
    _starting = null;
  }
}

Future<void> _show(
  FlutterLocalNotificationsPlugin notifications,
  RemoteMessage message,
) async {
  final title = message.notification?.title ?? '';
  final body = message.notification?.body ?? '';
  if (title.isEmpty && body.isEmpty) {
    return;
  }
  final route = pushRouteFromData(message.data);
  await notifications.show(
    id: message.hashCode & 0x7fffffff,
    title: title,
    body: body,
    payload: route,
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        ordersChannelId,
        ordersChannelName,
        channelDescription: 'Order updates',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
  );
}

void _open(GoRouter router, String? route) {
  if (route == null) {
    return;
  }
  router.go(route);
}
