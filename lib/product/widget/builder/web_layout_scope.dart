import 'package:flutter/widgets.dart';

/// Tells pages under `WebShell` whether the web sidebar is taking over the
/// main navigation. Absent on mobile, where [hasSidebar] always returns false.
final class WebLayoutScope extends InheritedWidget {
  const WebLayoutScope({
    required this.isSidebarVisible,
    required super.child,
    super.key,
  });

  final bool isSidebarVisible;

  /// True only under `WebShell`, so never in the mobile apps.
  static bool isPresent(BuildContext context) =>
      context.getInheritedWidgetOfExactType<WebLayoutScope>() != null;

  static bool hasSidebar(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<WebLayoutScope>()
          ?.isSidebarVisible ??
      false;

  @override
  bool updateShouldNotify(WebLayoutScope oldWidget) =>
      isSidebarVisible != oldWidget.isSidebarVisible;
}
