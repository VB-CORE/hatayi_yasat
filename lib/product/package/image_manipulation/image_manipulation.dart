import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:lifeclient/product/generated/assets.gen.dart';

@immutable
final class ImageManipulation {
  const ImageManipulation._init();
  static const ImageManipulation _instance = ImageManipulation._init();
  static ImageManipulation get instance => _instance;

  /// Returns [bytes] as a PNG with the watermark on top.
  Future<Uint8List?> addWatermark(Uint8List bytes) async {
    final image = img.decodeImage(bytes);
    final watermark = await _getWatermarkImage(image);
    if (image == null || watermark == null) return null;
    img.compositeImage(image, watermark, center: true);
    return img.encodePng(image);
  }

  /// We resize our watermark image according to the image size to be merged.
  Future<img.Image?> _getWatermarkImage(img.Image? image) async {
    if (image == null) return null;
    final data = await rootBundle.load(Assets.icons.icWatermark.path);
    final watermark = img.decodeImage(data.buffer.asUint8List());
    if (watermark == null) return null;
    return img.copyResize(watermark, width: image.width);
  }
}
