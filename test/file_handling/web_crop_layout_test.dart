import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:lifeclient/product/package/photo_picker/web_crop_layout.dart';

void main() {
  test('crop area is capped on a wide window', () {
    expect(WebCropLayout.areaFor(const Size(1920, 1080)), const Size(500, 500));
  });

  test('crop area leaves room for the dialog on a phone sized window', () {
    expect(WebCropLayout.areaFor(const Size(390, 700)), const Size(262, 380));
  });

  test('crop area never collapses', () {
    expect(WebCropLayout.areaFor(const Size(100, 100)), const Size(200, 200));
  });

  test('preset locks the ratio, original leaves it free', () {
    final ratio = WebCropLayout.ratioOf(CropAspectRatioPreset.ratio4x3);

    expect(ratio?.ratioX, 4);
    expect(ratio?.ratioY, 3);
    expect(WebCropLayout.ratioOf(CropAspectRatioPreset.original), isNull);
  });
}
