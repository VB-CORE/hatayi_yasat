import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lifeclient/product/init/language/locale_keys.g.dart';
import 'package:lifeclient/product/package/photo_picker/photo_pick_support.dart';

final class PlatformPhotoPickSupport implements PhotoPickSupport {
  const PlatformPhotoPickSupport();

  @override
  Future<LostDataResponse?> retrieveLostData(ImagePicker picker) async {
    if (!Platform.isAndroid) return null;
    return picker.retrieveLostData();
  }

  @override
  Future<CroppedFile?> crop(
    BuildContext context, {
    required String sourcePath,
    required List<CropAspectRatioPreset> aspectRatioPresets,
  }) => ImageCropper().cropImage(
    sourcePath: sourcePath,
    uiSettings: [
      AndroidUiSettings(
        toolbarTitle: LocaleKeys.component_picker_cropperTitle.tr(),
        initAspectRatio: aspectRatioPresets.first,
        lockAspectRatio: true,
        aspectRatioPresets: aspectRatioPresets,
      ),
      IOSUiSettings(
        title: LocaleKeys.component_picker_cropperTitle.tr(),
        aspectRatioPresets: aspectRatioPresets,
      ),
    ],
  );
}
