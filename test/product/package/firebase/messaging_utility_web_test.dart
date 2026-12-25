@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeclient/product/package/firebase/messaging_utility.dart';

void main() {
  // No Firebase app here: reaching the plugin would throw.
  test('init completes without the Notification API', () async {
    final notification = globalContext['Notification'];
    globalContext.delete('Notification'.toJS);
    addTearDown(() => globalContext['Notification'] = notification);

    await expectLater(MessagingUtility.init(), completes);
  });
}
