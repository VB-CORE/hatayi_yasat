import 'dart:async';
import 'dart:js_interop';

import 'package:lifeclient/product/package/maps/maps_support.dart';
import 'package:web/web.dart' as web;

final class PlatformMapsSupport implements MapsSupport {
  const PlatformMapsSupport();

  static const String _apiKey = String.fromEnvironment('MAPS_WEB_API_KEY');

  static bool _isAvailable = false;

  @override
  bool get isAvailable => _isAvailable;

  @override
  Future<void> load() async {
    if (_apiKey.isEmpty) return;

    final loaded = Completer<bool>();
    void complete({required bool isLoaded}) {
      if (!loaded.isCompleted) loaded.complete(isLoaded);
    }

    void onLoad(web.Event _) => complete(isLoaded: true);
    void onError(web.Event _) => complete(isLoaded: false);

    final script = web.HTMLScriptElement()
      ..src = 'https://maps.googleapis.com/maps/api/js?key=$_apiKey'
      ..onload = onLoad.toJS
      ..onerror = onError.toJS;
    web.document.head?.append(script);
    _isAvailable = await waitForMapsScript(loaded.future);
  }

  @override
  bool get supportsMyLocation => false;
}
