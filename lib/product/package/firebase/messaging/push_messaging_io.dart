import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:lifeclient/product/package/firebase/messaging/push_messaging.dart';

final class PlatformPushMessaging implements PushMessaging {
  const PlatformPushMessaging();

  @override
  Future<void> requestPermission() =>
      FirebaseMessaging.instance.requestPermission();

  @override
  Future<void> subscribeToTopic(String topic) =>
      FirebaseMessaging.instance.subscribeToTopic(topic);
}
