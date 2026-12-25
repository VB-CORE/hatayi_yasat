import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:kartal/kartal.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/utility/constants/app_icons.dart';
import 'package:lifeclient/product/utility/extension/web_size_extension.dart';
import 'package:lifeclient/product/widget/opacity/custom_opacity.dart';

class CustomSpeedDial extends StatelessWidget {
  const CustomSpeedDial({
    required this.children,
    super.key,
  });

  final List<SpeedDialChild> children;
  @override
  Widget build(BuildContext context) {
    return SpeedDial(
      buttonSize: const Size.square(
        WidgetSizes.spacingXxl6,
      ),
      childrenButtonSize: Size(
        context.webCappedWidth(0.6),
        context.sized.dynamicHeight(0.1),
      ),
      backgroundColor: context.general.colorScheme.tertiary,
      foregroundColor: context.general.colorScheme.onTertiary,
      elevation: WidgetSizes.spacingXs,
      iconTheme: const IconThemeData(size: WidgetSizes.spacingXl),
      icon: AppIcons.add,
      activeIcon: AppIcons.close,
      overlayColor: context.general.colorScheme.surface,
      overlayOpacity: CustomOpacity.perCent60.value,
      spacing: WidgetSizes.spacingXsMid,
      children: children,
    );
  }
}
