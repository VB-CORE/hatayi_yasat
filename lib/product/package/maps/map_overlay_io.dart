import 'package:flutter/widgets.dart';
import 'package:lifeclient/product/package/maps/map_overlay.dart';

final class PlatformMapOverlay implements MapOverlay {
  const PlatformMapOverlay();

  @override
  Widget wrap({required Widget child}) => child;
}
