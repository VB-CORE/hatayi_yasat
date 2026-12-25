import 'dart:typed_data';

import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/image_manipulation/image_manipulation.dart';
import 'package:lifeclient/product/package/share/app_share_io.dart'
    if (dart.library.js_interop) 'package:lifeclient/product/package/share/app_share_web.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

final class ImageCompressAndWaterMark {
  ImageCompressAndWaterMark(this.storeModel);

  static const String _shareFileName = 'watermark_result_image.png';

  final ScreenshotController _screenshotController = ScreenshotController();
  ScreenshotController get screenshotController => _screenshotController;
  XFile? _screenShot;

  final StoreModel storeModel;

  Future<XFile?> _makeFile(Uint8List response) async {
    final compressed = await FileCompress(
      response,
    ).compressByteFile(quality: FileQualities.low);
    if (compressed == null) return null;

    final watermarked = await ImageManipulation.instance.addWatermark(
      compressed,
    );
    if (watermarked == null) return null;
    return const PlatformAppShare().toShareFile(watermarked, _shareFileName);
  }

  Future<void> capture() async {
    final response = await screenshotController.capture();
    if (response == null) return;
    _screenShot = await _makeFile(response);
  }

  Future<void> share() async {
    if (_screenShot == null) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [_screenShot!],
        subject: '${storeModel.name}${storeModel.description}',
      ),
    );
  }
}
