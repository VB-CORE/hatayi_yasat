import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:image_cropper/image_cropper.dart';

/// Sizing rules of the web crop dialog, kept free of web imports for testing.
abstract final class WebCropLayout {
  static const double _maxSide = 500;
  static const double _minSide = 200;

  /// Space the plugin's dialog takes around the crop area: inset and content
  /// padding horizontally; inset, header, zoom slider and buttons vertically.
  static const double _horizontalChrome = 128;
  static const double _verticalChrome = 320;

  static Size areaFor(Size available) => Size(
    _side(available.width - _horizontalChrome),
    _side(available.height - _verticalChrome),
  );

  /// Null when the preset leaves the ratio free (e.g. `original`).
  static CropAspectRatio? ratioOf(CropAspectRatioPreset preset) {
    final data = preset.data;
    if (data == null) return null;
    final (x, y) = data;
    return CropAspectRatio(ratioX: x.toDouble(), ratioY: y.toDouble());
  }

  static double _side(double value) =>
      math.max(_minSide, math.min(_maxSide, value));
}
