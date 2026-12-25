import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/init/language/locale_keys.g.dart';
import 'package:lifeclient/product/widget/general/general_info_banner.dart';

/// Takes the place of a map when maps cannot be shown.
final class MapUnavailableView extends StatelessWidget {
  const MapUnavailableView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const PagePadding.horizontalHighSymmetric(),
        child: GeneralInfoBanner(
          message: LocaleKeys.component_map_unavailable.tr(),
        ),
      ),
    );
  }
}
