import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/model/enum/approve_dialog_type.dart';
import 'package:lifeclient/product/model/enum/platform_exception_enum.dart';
import 'package:lifeclient/product/model/picked_item.dart';
import 'package:lifeclient/product/package/photo_picker/photo_pick_support.dart';
import 'package:lifeclient/product/package/photo_picker/photo_pick_support_io.dart'
    if (dart.library.js_interop) 'package:lifeclient/product/package/photo_picker/photo_pick_support_web.dart';
import 'package:lifeclient/product/package/settings/custom_app_settings.dart';
import 'package:lifeclient/product/widget/dialog/approve_dialog.dart';

enum PhotoPickType {
  gallery,
  camera,
}

// TODO(photo-picker): PhotoPickerManager
final class PhotoPickerManager {
  PhotoPickerManager({
    required this.context,
    PhotoPickSupport support = const PlatformPhotoPickSupport(),
  }) : _support = support;

  final PhotoPickSupport _support;
  final ImagePicker _picker = ImagePicker();
  final BuildContext context;

  Future<PickedPhoto?> pickPhoto({
    required PhotoPickType type,
    List<CropAspectRatioPreset> aspectRatioPresets = const [
      CropAspectRatioPreset.ratio4x3,
    ],
  }) async {
    XFile? mediaFile;
    try {
      switch (type) {
        case PhotoPickType.gallery:
          mediaFile = await _picker.pickImage(source: ImageSource.gallery);
        case PhotoPickType.camera:
          mediaFile = await _picker.pickImage(source: ImageSource.camera);
      }
    } on PlatformException catch (e) {
      await _handlePickerError(e.code);
    }
    if (type == PhotoPickType.camera) mediaFile ??= await _retrieveLostFile();
    if (mediaFile == null || !context.mounted) return null;

    final croppedFile = await _support.crop(
      context,
      sourcePath: mediaFile.path,
      aspectRatioPresets: aspectRatioPresets,
    );
    if (croppedFile == null) return null;
    final compressed = await FileCompress(
      await croppedFile.readAsBytes(),
    ).compressByteFile();
    if (compressed == null) return null;
    return PickedPhoto(compressed);
  }

  Future<XFile?> _retrieveLostFile() async {
    final response = await _support.retrieveLostData(_picker);
    if (response == null || response.isEmpty) return null;
    final exception = response.exception;
    if (exception != null) {
      await _handlePickerError(exception.code);
      return null;
    }
    return response.file;
  }

  Future<void> _handlePickerError(String message) async {
    final type = PlatformExceptionEnum.fromValue(message);

    if (type == null || !context.mounted || !CustomAppSettings.isSupported) {
      return;
    }

    /// now only support access denied
    final response = await ApproveDialog.showWithKey(
      context: context,
      type: ApproveDialogType.cameraPermission,
    );

    if (!response) return;
    await CustomAppSettings.open(
      type: CustomAppSettingsType.libraryPermission,
    );
  }
}
