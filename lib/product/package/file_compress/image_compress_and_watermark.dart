import 'dart:typed_data';

import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/image_manipulation/image_manipulation.dart';
import 'package:lifeclient/product/package/share/custom_share.dart';
import 'package:screenshot/screenshot.dart';

final class ImageCompressAndWaterMark {
  ImageCompressAndWaterMark(this.storeModel);

  static const String _shareFileName = 'watermark_result_image.png';

  final ScreenshotController _screenshotController = ScreenshotController();
  ScreenshotController get screenshotController => _screenshotController;
  Uint8List? _screenShot;

  final StoreModel storeModel;

  Future<Uint8List?> _watermark(Uint8List response) async {
    final compressed = await FileCompress(
      response,
    ).compressByteFile(quality: FileQualities.low);
    if (compressed == null) return null;

    return ImageManipulation.instance.addWatermark(compressed);
  }

  Future<void> capture() async {
    final response = await screenshotController.capture();
    if (response == null) return;
    _screenShot = await _watermark(response);
  }

  Future<void> share() async {
    final screenShot = _screenShot;
    if (screenShot == null) return;
    await CustomShare.shareImageBytes(
      bytes: screenShot,
      fileName: _shareFileName,
      subject: '${storeModel.name}${storeModel.description}',
    );
  }
}
