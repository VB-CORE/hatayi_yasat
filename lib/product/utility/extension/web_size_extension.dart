import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lifeclient/product/utility/constants/app_breakpoints.dart';
import 'package:lifeclient/product/widget/builder/web_layout_scope.dart';

/// Viewport ratios that stay in phone proportions inside the web shell.
/// The mobile apps, tablets included, get the plain ratio.
///
/// Exists to tame the usages that predate the ban (CLAUDE.md §6); new layouts
/// must not size themselves from the viewport.
extension WebSizeExtension on BuildContext {
  /// [factor] of the width, never taken from a wider screen than a phone.
  double webCappedWidth(double factor) {
    final width = MediaQuery.sizeOf(this).width;
    if (!WebLayoutScope.isPresent(this)) return width * factor;
    return math.min(width, AppBreakpoints.phoneMaxWidth) * factor;
  }

  /// [factor] of the height, never taken from a shorter screen than a phone.
  /// Only for content that scrolls: a sheet or dialog would leave the window.
  double webFlooredHeight(double factor) {
    final height = MediaQuery.sizeOf(this).height;
    if (!WebLayoutScope.isPresent(this)) return height * factor;
    return math.max(height, AppBreakpoints.phoneMinHeight) * factor;
  }
}
