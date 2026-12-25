import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/features/sub_feature/map_picker/map_place_picker_mixin.dart';
import 'package:lifeclient/product/generated/assets.gen.dart';
import 'package:lifeclient/product/init/language/locale_keys.g.dart';
import 'package:lifeclient/product/package/maps/map_overlay_io.dart'
    if (dart.library.js_interop) 'package:lifeclient/product/package/maps/map_overlay_web.dart';
import 'package:lifeclient/product/package/maps/maps_support.dart';
import 'package:lifeclient/product/package/maps/maps_support_io.dart'
    if (dart.library.js_interop) 'package:lifeclient/product/package/maps/maps_support_web.dart';
import 'package:lifeclient/product/widget/general/index.dart';
import 'package:lifeclient/product/widget/general/map_unavailable_view.dart';

class MapPlacePicker extends StatefulWidget {
  const MapPlacePicker({
    required this.initialPosition,
    this.mapsSupport = const PlatformMapsSupport(),
    super.key,
  });

  final LatLng initialPosition;
  final MapsSupport mapsSupport;

  @override
  State<MapPlacePicker> createState() => _MapPlacePickerState();
}

class _MapPlacePickerState extends State<MapPlacePicker>
    with MapPlacePickerMixin {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(LocaleKeys.component_mapPicker_title).tr(),
      ),
      body: !widget.mapsSupport.isAvailable
          ? const MapUnavailableView()
          : ValueListenableBuilder<MapPickerState>(
              valueListenable: pickerStateNotifier,
              builder: (context, state, child) {
                return Stack(
                  children: [
                    GoogleMap(
                      onTap: onTappedFromMap,
                      onMapCreated: (controller) {
                        onGoogleMapCreated();
                      },
                      initialCameraPosition: initialCameraPosition,
                      markers: {
                        if (state.selectedLocation != null)
                          Marker(
                            markerId: MarkerId(selectedLocationId),
                            position: state.selectedLocation!,
                          ),
                      },
                    ),
                    Positioned(
                      bottom: WidgetSizes.spacingMx,
                      right: WidgetSizes.spacingMx,
                      left: WidgetSizes.spacingMx,
                      child: const PlatformMapOverlay().wrap(
                        child: GeneralButtonV2.active(
                          label: LocaleKeys
                              .component_mapPicker_selectedLocationSave
                              .tr(),
                          action: completeSelection,
                          isEnabled: state.selectedLocation != null,
                        ),
                      ),
                    ),
                    if (!state.isMapCreated)
                      Center(child: Assets.lottie.loadingGray.lottie()),
                  ],
                );
              },
            ),
    );
  }
}
