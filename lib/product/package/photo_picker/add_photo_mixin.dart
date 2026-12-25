import 'package:flutter/material.dart';
import 'package:lifeclient/product/package/photo_picker/dotted_add_photo_button.dart';
import 'package:lifeclient/product/package/photo_picker/photo_picker_manager.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';
import 'package:lifeclient/product/widget/sheet/media_photo_sheet.dart';

mixin AddPhotoMixin on State<DottedAddPhotoButton> {
  PickedPhoto? photoFile;
  Future<PickedPhoto?> _pickImage() async {
    final response = await MediaOrPhoto.openSheet(context);
    if (response == null) return null;
    if (!mounted) return null;
    final file =
        await PhotoPickerManager(context: context).pickPhoto(type: response);
    if (file == null) return null;
    return file;
  }

  Future<void> fetchAndAddNewImage() async {
    final file = await _pickImage();
    if (file == null) return;
    setState(() {
      photoFile = file;
    });
    widget.onSelected(file);
  }
}
