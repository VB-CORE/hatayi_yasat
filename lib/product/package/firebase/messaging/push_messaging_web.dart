import 'package:lifeclient/product/package/firebase/messaging/push_messaging.dart';

final class PlatformPushMessaging implements PushMessaging {
  const PlatformPushMessaging();

  /// Not asked until web push exists (#508): this runs at startup without a
  /// user gesture, which browsers block or penalise.
  @override
  Future<void> requestPermission() async {}

  /// The web FCM SDK cannot subscribe to topics.
  @override
  Future<void> subscribeToTopic(String topic) async {}
}
