import 'package:flutter/material.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/widget/builder/web_layout_scope.dart';

class SheetGapDivider extends StatelessWidget {
  const SheetGapDivider({super.key});

  static const double _indentFactor = .4;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Web sheets are narrower than the card, so a screen ratio would
        // shrink the handle to a dot there.
        final width =
            WebLayoutScope.isPresent(context) && constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        return Divider(
          indent: width * _indentFactor,
          endIndent: width * _indentFactor,
          thickness: WidgetSizes.spacingXxs,
        );
      },
    );
  }
}
