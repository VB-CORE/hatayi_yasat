import 'package:flutter/material.dart';
import 'package:kartal/kartal.dart';
import 'package:lifeclient/product/package/file_picker/default_file_extension.dart';
import 'package:lifeclient/product/package/file_picker/file_picker_manager.dart';
import 'package:lifeclient/product/package/file_picker/upload_file_section_v2.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';

/// UploadFileV2Mixin is a mixin used for
/// - picking a file using [FilePickerManager]
/// - notifying ui the picked file using [documentFileNotifier]
mixin UploadFileMixin on State<UploadFileSection> {
  final ValueNotifier<PickedDocument?> _documentFileNotifier = ValueNotifier<PickedDocument?>(null);

  ValueNotifier<PickedDocument?> get documentFileNotifier => _documentFileNotifier;

  bool isFilePicked(PickedDocument? file) =>
      file != null && file.name.ext.isNotNullOrNoEmpty;

  Future<void> pickFile() async {
    context.general.unfocus();
    final allowedExtension =
        widget.allowedExtension ?? DefaultFileExtension.documentExtensionList;
    final result = await FilePickerManager.pickFile(
      allowedExtensions: allowedExtension,
    );
    if (result == null) return;
    final validator = widget.fileValidator;
    if (validator != null && !validator(result)) return;
    file = result;
    widget.onFilePicked(result);
  }

  set file(PickedDocument file) {
    _documentFileNotifier.value = file;
  }

  Future<void> showPdfFilePreview(PickedDocument fileForPreview) async {
    await FilePickerManager.platform.preview(context, fileForPreview);
  }
}
