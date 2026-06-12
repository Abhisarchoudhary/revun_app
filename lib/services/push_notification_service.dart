import 'dart:io' show Platform;

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:revun/api/api_service/notification_service.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/navigation.dart';

/// Top-level background handler for FCM. MUST be a top-level (or static)
/// function annotated with `@pragma('vm:entry-point')` because it runs in a
/// separate isolate when the app is backgrounded/terminated.
///
/// Notification-type messages are shown by the OS automatically while the app
/// is in the background; for data-only messages we surface a local
/// notification through awesome_notifications.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM background message: ${message.messageId}');
  await PushNotificationService.showNotificationFromMessage(message);
}

/// Centralizes Firebase Cloud Messaging + awesome_notifications wiring:
/// permission, token retrieval, foreground display, and tap routing.
///
/// Split of responsibilities:
///  - [init] is called once at app start (main.dart) to register channels and
///    message listeners (foreground / background / tap).
///  - [requestPermissionAndGetToken] is called from the home screen after
///    login to prompt for permission and fetch the FCM token.
class PushNotificationService {
  PushNotificationService._();

  static const String _channelKey = 'high_importance_channel';

  /// One-time setup of channels + all message listeners. Safe to call once
  /// from main.dart after Firebase has been initialized.
  static Future<void> init() async {
    await AwesomeNotifications().initialize(
      // null -> use the app's default launcher icon for the small icon.
      null,
      [
        NotificationChannel(
          channelKey: _channelKey,
          channelName: 'Push notifications',
          channelDescription: 'General push notifications from Revun',
          importance: NotificationImportance.High,
          defaultColor: const Color(0xFF20364D),
          ledColor: Colors.white,
          playSound: true,
          enableVibration: true,
        ),
      ],
      debug: kDebugMode,
    );

    // Tap routing for notifications shown via awesome_notifications.
    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceivedMethod,
    );

    // Register the background isolate handler.
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Show data/notification payloads while the app is in the foreground.
    FirebaseMessaging.onMessage.listen(showNotificationFromMessage);

    // App opened from background by tapping an OS notification.
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageNavigation);

    // iOS: also present banner/sound while app is foregrounded.
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // FCM tokens rotate; re-register with the backend when logged in.
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      if (token == null) return;
      _registerToken(newToken);
    });
  }

  /// Requests notification permission and returns the FCM device token.
  /// Called from the home screen after login.
  static Future<String?> requestPermissionAndGetToken() async {
    try {
      // OS-level FCM permission (no-op if already decided).
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // Ensure awesome_notifications is also allowed to post.
      final allowed = await AwesomeNotifications().isNotificationAllowed();
      if (!allowed) {
        await AwesomeNotifications()
            .requestPermissionToSendNotifications();
      }

      // iOS: getToken() throws [apns-token-not-set] until APNS registration
      // completes. Poll briefly; if it never arrives (e.g. iOS Simulator),
      // skip token fetch instead of crashing.
      if (!kIsWeb && Platform.isIOS) {
        final apnsToken = await _waitForApnsToken();
        if (apnsToken == null) {
          debugPrint('APNS token unavailable (simulator / not registered); '
              'skipping FCM token fetch.');
          return null;
        }
      }

      final fcmToken = await FirebaseMessaging.instance.getToken();
      debugPrint('FCM token (home): $fcmToken');

      if (fcmToken != null) {
        await _registerToken(fcmToken);
      }

      // Cold start: app launched by tapping an OS notification.
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageNavigation(initialMessage);
      }

      return fcmToken;
    } catch (e) {
      debugPrint('Error requesting permission / getting FCM token: $e');
      return null;
    }
  }

  /// Polls for the iOS APNS token until it is available or a short timeout
  /// elapses. Returns null if it never arrives (e.g. iOS Simulator).
  static Future<String?> _waitForApnsToken() async {
    var apnsToken = await FirebaseMessaging.instance.getAPNSToken();
    var tries = 0;
    while (apnsToken == null && tries < 5) {
      await Future.delayed(const Duration(seconds: 1));
      apnsToken = await FirebaseMessaging.instance.getAPNSToken();
      tries++;
    }
    return apnsToken;
  }

  /// Sends the FCM [fcmToken] to the backend for this device.
  static Future<void> _registerToken(String fcmToken) async {
    await NotificationService.registerDeviceToken(
      token: fcmToken,
      platform: _platform,
    );
  }

  /// Platform string expected by the backend: "android" | "ios" | "web".
  static String get _platform {
    if (kIsWeb) return 'web';
    return Platform.isIOS ? 'ios' : 'android';
  }

  /// Builds and displays a local notification from an FCM [message].
  static Future<void> showNotificationFromMessage(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    final title = notification?.title ?? data['title'];
    final body = notification?.body ?? data['body'];

    // Nothing meaningful to show.
    if (title == null && body == null) return;

    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _notificationId(message),
          channelKey: _channelKey,
          title: title,
          body: body,
          payload: data.map((key, value) => MapEntry(key, value?.toString())),
          notificationLayout: NotificationLayout.Default,
        ),
      );
    } catch (e) {
      debugPrint('Error showing local notification: $e');
    }
  }

  /// Handles tap on an awesome_notifications notification.
  @pragma('vm:entry-point')
  static Future<void> _onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    debugPrint('Notification tapped: ${receivedAction.payload}');
    _navigateToNotifications();
  }

  /// Handles tap on an OS-delivered FCM notification (warm/cold start).
  static void _handleMessageNavigation(RemoteMessage message) {
    debugPrint('FCM notification opened: ${message.data}');
    _navigateToNotifications();
  }

  /// Routes to the in-app notifications screen. Deferred to the next frame so
  /// the navigator is ready even on cold start.
  static void _navigateToNotifications() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // TODO: branch on payload type/id to deep-link to the relevant screen.
      NavigationService.navigateTo(AppRoutes.notificationPage);
    });
  }

  /// Stable positive 32-bit id derived from the message.
  static int _notificationId(RemoteMessage message) {
    final seed = message.messageId ?? message.hashCode.toString();
    return seed.hashCode & 0x7fffffff;
  }
}
