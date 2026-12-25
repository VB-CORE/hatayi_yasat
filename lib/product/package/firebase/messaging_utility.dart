import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/core/dependency/project_dependency_items.dart';
import 'package:lifeclient/core/service/analytics/model/analytics_event.dart';
import 'package:lifeclient/product/init/language/locale_keys.g.dart';
import 'package:lifeclient/product/package/firebase/messaging/push_messaging.dart';
import 'package:lifeclient/product/package/firebase/messaging/push_messaging_io.dart'
    if (dart.library.js_interop) 'package:lifeclient/product/package/firebase/messaging/push_messaging_web.dart';

@immutable
final class MessagingUtility {
  const MessagingUtility._();

  static Future<void> init({
    PushMessaging messaging = const PlatformPushMessaging(),
  }) async {
    await messaging.requestPermission();
    await Future.wait([
      messaging.subscribeToTopic(NotificationTopics.toAll.rawValue),
      messaging.subscribeToTopic(NotificationTopics.forCampaign.rawValue),
      messaging.subscribeToTopic(NotificationTopics.news.rawValue),
      messaging.subscribeToTopic(NotificationTopics.advertise.rawValue),
      messaging.subscribeToTopic(NotificationTopics.toAllLinked.rawValue),
    ]);
  }

  static Future<String> getToken() async {
    return await FirebaseMessaging.instance.getToken() ?? '';
  }

  static Future<NotificationModel?> getInitialData() async {
    final response = await FirebaseMessaging.instance.getInitialMessage();

    final messageBody = response?.data;
    if (messageBody == null || messageBody.isEmpty) return null;
    return NotificationModel.fromJson(messageBody);
  }

  /// This method is used to listen notification when user in app
  static void listenData({
    required ValueChanged<MapEntry<String, NotificationModel>>
    onMessageHandleInApp,
    required ValueChanged<NotificationModel> onMessageHandle,
  }) {
    FirebaseMessaging.onMessageOpenedApp.listen((event) {
      final messageBody = event.data;
      if (messageBody.isEmpty) return;
      final model = NotificationModel.fromJson(messageBody);
      ProjectDependencyItems.analyticsService.logEvent(
        AnalyticsEvent.notificationOpen,
        parameters: {AnalyticsParameter.notificationType: _typeOf(model)},
      );
      onMessageHandle.call(model);
    });

    FirebaseMessaging.onMessage.listen((event) {
      final messageBody = event.data;
      if (messageBody.isEmpty) return;
      onMessageHandleInApp.call(
        MapEntry(
          event.notification?.body ??
              LocaleKeys.notification_defaultMessage.tr(),
          NotificationModel.fromJson(messageBody),
        ),
      );
    });
  }

  static String _typeOf(NotificationModel model) {
    if (model.campaignId != null) return 'campaign';
    if (model.newsId != null) return 'news';
    if (model.advertiseId != null) return 'advertise';
    if (model.link != null) return 'link';
    return 'general';
  }
}
