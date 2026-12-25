import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/features/place_detail/view/place_detail_view.dart';
import 'package:lifeclient/features/sub_feature/map_picker/map_place_picker.dart';
import 'package:lifeclient/features/tourism/view/tourism_map_view.dart';
import 'package:lifeclient/product/package/maps/maps_support.dart';
import 'package:lifeclient/product/widget/general/general_button.dart';
import 'package:lifeclient/product/widget/general/map_unavailable_view.dart';

final class _UnavailableMapsSupport implements MapsSupport {
  const _UnavailableMapsSupport();

  @override
  Future<void> load() async {}

  @override
  bool get isAvailable => false;

  @override
  bool get supportsMyLocation => false;
}

void main() {
  const mapsSupport = _UnavailableMapsSupport();

  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: child)),
    );
    await tester.pump();
  }

  void expectFallback(WidgetTester tester) {
    expect(tester.takeException(), isNull);
    expect(find.byType(MapUnavailableView), findsOneWidget);
    expect(find.byType(GoogleMap), findsNothing);
  }

  group('waitForMapsScript', () {
    test('is true when the script loads', () async {
      expect(await waitForMapsScript(Future.value(true)), isTrue);
    });

    test('is false when the script fails', () async {
      expect(await waitForMapsScript(Future.value(false)), isFalse);
    });

    testWidgets('gives up after the timeout', (tester) async {
      bool? isLoaded;
      unawaited(
        waitForMapsScript(
          Completer<bool>().future,
        ).then((value) => isLoaded = value),
      );

      await tester.pump(const Duration(seconds: 4));
      expect(isLoaded, isNull);

      await tester.pump(const Duration(seconds: 2));
      expect(isLoaded, isFalse);
    });
  });

  group('without maps', () {
    testWidgets('tourism map shows the fallback', (tester) async {
      await pump(tester, const TourismMapView(mapsSupport: mapsSupport));

      expectFallback(tester);
    });

    testWidgets('address card shows the fallback and stays tappable', (
      tester,
    ) async {
      var tapCount = 0;
      await pump(
        tester,
        Scaffold(
          body: PlaceAddressCard(
            latLong: const GeoPoint(36.2, 36.16),
            mapsSupport: mapsSupport,
            onTap: () async => tapCount++,
          ),
        ),
      );

      expectFallback(tester);
      await tester.tap(find.byType(PlaceAddressCard));
      await tester.pumpAndSettle();
      expect(tapCount, 1);
    });

    testWidgets('map picker offers no location to save', (tester) async {
      await pump(
        tester,
        const MapPlacePicker(
          initialPosition: LatLng(36.2, 36.16),
          mapsSupport: mapsSupport,
        ),
      );

      expectFallback(tester);
      expect(find.byType(GeneralButtonV2), findsNothing);
    });
  });
}
