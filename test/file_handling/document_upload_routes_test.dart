import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeclient/product/navigation/app_router.dart';
import 'package:lifeclient/product/widget/general/document_upload_gate.dart';

GoRoute? _findByName(List<RouteBase> routes, String name) {
  for (final route in routes) {
    if (route is GoRoute && route.name == name) return route;
    final nested = _findByName(route.routes, name);
    if (nested != null) return nested;
  }
  return null;
}

void main() {
  for (final name in ['Merchant Application', 'ScholarShip Request Form']) {
    testWidgets('$name route is behind DocumentUploadGate', (tester) async {
      final route = _findByName($appRoutes, name)!;
      Widget? page;

      // Built from a host route: it gives a real context and state while
      // skipping the guard redirect, and the page itself is never inflated.
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) {
                  page = route.builder!(context, state);
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      );

      expect(page, isA<DocumentUploadGate>());
    });
  }
}
