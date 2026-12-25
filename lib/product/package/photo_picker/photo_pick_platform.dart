import 'package:flutter/widgets.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

/// Steps of the photo pick flow that differ between mobile and web.
abstract interface class PhotoPickPlatform {
  /// Photo of a camera session whose activity was killed by Android;
  /// null where that cannot happen.
  Future<LostDataResponse?> retrieveLostData(ImagePicker picker);

  Future<CroppedFile?> crop(
    BuildContext context, {
    required String sourcePath,
    required List<CropAspectRatioPreset> aspectRatioPresets,
  });
}
