import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lifeclient/product/init/language/locale_keys.g.dart';
import 'package:lifeclient/product/package/photo_picker/photo_pick_support.dart';
import 'package:lifeclient/product/package/photo_picker/web_crop_layout.dart';

final class PlatformPhotoPickSupport implements PhotoPickSupport {
  const PlatformPhotoPickSupport();

  @override
  Future<LostDataResponse?> retrieveLostData(ImagePicker picker) async => null;

  /// Needs `web/cropperjs`, loaded by `web/index.html`.
  @override
  Future<CroppedFile?> crop(
    BuildContext context, {
    required String sourcePath,
    required List<CropAspectRatioPreset> aspectRatioPresets,
  }) async {
    final area = WebCropLayout.areaFor(MediaQuery.sizeOf(context));
    return ImageCropper().cropImage(
      sourcePath: sourcePath,
      aspectRatio: WebCropLayout.ratioOf(aspectRatioPresets.first),
      uiSettings: [
        WebUiSettings(
          context: context,
          size: CropperSize(
            width: area.width.toInt(),
            height: area.height.toInt(),
          ),
          viewwMode: WebViewMode.mode_1,
          translations: WebTranslations(
            title: LocaleKeys.component_picker_cropperTitle.tr(),
            rotateLeftTooltip: LocaleKeys.component_picker_rotateLeft.tr(),
            rotateRightTooltip: LocaleKeys.component_picker_rotateRight.tr(),
            cancelButton: LocaleKeys.button_cancel.tr(),
            cropButton: LocaleKeys.button_save.tr(),
          ),
        ),
      ],
    );
  }
}
