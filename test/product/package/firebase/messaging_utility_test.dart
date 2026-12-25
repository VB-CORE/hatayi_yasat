import 'package:flutter_test/flutter_test.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/firebase/messaging/push_messaging.dart';
import 'package:lifeclient/product/package/firebase/messaging_utility.dart';

final class _FakePushMessaging implements PushMessaging {
  final calls = <String>[];

  @override
  Future<void> requestPermission() async => calls.add('permission');

  @override
  Future<void> subscribeToTopic(String topic) async => calls.add(topic);
}

void main() {
  test('asks for permission, then subscribes to the five topics', () async {
    final messaging = _FakePushMessaging();

    await MessagingUtility.init(messaging: messaging);

    expect(messaging.calls, [
      'permission',
      NotificationTopics.toAll.rawValue,
      NotificationTopics.forCampaign.rawValue,
      NotificationTopics.news.rawValue,
      NotificationTopics.advertise.rawValue,
      NotificationTopics.toAllLinked.rawValue,
    ]);
  });
}
