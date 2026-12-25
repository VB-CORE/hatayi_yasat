@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeclient/product/package/firebase/messaging/push_messaging_web.dart';

void main() {
  test('startup does not prompt for notification permission', () async {
    final original = globalContext['Notification'];
    addTearDown(() => globalContext['Notification'] = original);
    var requests = 0;
    globalContext['Notification'] = JSObject()
      ..['requestPermission'] = (() {
        requests++;
        return Future<JSString>.value('default'.toJS).toJS;
      }).toJS;

    await const PlatformPushMessaging().requestPermission();

    expect(requests, 0);
  });
}
