import 'package:flutter/widgets.dart';
import 'package:lifeclient/product/package/maps/map_overlay.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

final class PlatformMapOverlay implements MapOverlay {
  const PlatformMapOverlay();

  @override
  Widget wrap({required Widget child}) => PointerInterceptor(child: child);
}
