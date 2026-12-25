import 'package:flutter/widgets.dart';

/// Lets widgets drawn over a map receive pointer events.
// ignore: one_member_abstracts
abstract interface class MapOverlay {
  Widget wrap({required Widget child});
}
