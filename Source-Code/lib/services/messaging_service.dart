import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../core/constants.dart';
import '../providers/donora_store.dart';
import 'firebase_service.dart';

/// Handles Firebase Cloud Messaging (FCM) permissions, device token retrieval,
/// and foreground push notifications routed into [DonoraStore].
class MessagingService {
  MessagingService({
    required this.firebaseService,
  });

  final FirebaseService firebaseService;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  String? _fcmToken;
  bool _permissionGranted = false;

  String? get fcmToken => _fcmToken;
  bool get permissionGranted => _permissionGranted;

  Future<void> initialize({DonoraStore? store}) async {
    if (!firebaseService.isAvailable) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      _permissionGranted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;

      _fcmToken = await messaging.getToken();

      await _foregroundSub?.cancel();
      _foregroundSub = FirebaseMessaging.onMessage.listen((message) {
        final title = message.notification?.title ?? 'Donora Update';
        final body = message.notification?.body ?? '';
        if (store != null && body.isNotEmpty) {
          store.addNotification(
            type: NotificationType.statusUpdate,
            title: title,
            body: body,
          );
        }
      });
    } catch (_) {
      // Safe no-op when running without native Firebase messaging.
    }
  }

  Future<void> dispose() async {
    await _foregroundSub?.cancel();
    _foregroundSub = null;
  }
}
