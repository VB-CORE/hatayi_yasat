import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:lifeclient/product/package/firebase/messaging/push_messaging.dart';
import 'package:web/web.dart' as web;

final class PlatformPushMessaging implements PushMessaging {
  const PlatformPushMessaging();

  @override
  Future<void> requestPermission() async {
    // Some browsers (e.g. iOS Safari tabs) have no Notification API at all.
    if (!globalContext.has('Notification')) return;
    await web.Notification.requestPermission().toDart;
  }

  /// The web FCM SDK cannot subscribe to topics.
  @override
  Future<void> subscribeToTopic(String topic) async {}
}
