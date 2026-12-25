abstract interface class PushMessaging {
  Future<void> requestPermission();

  Future<void> subscribeToTopic(String topic);
}
