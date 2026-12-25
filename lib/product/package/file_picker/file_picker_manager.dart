import 'package:flutter/material.dart';
import 'package:lifeclient/product/package/file_picker/default_file_extension.dart';
import 'package:lifeclient/product/package/file_picker/document_platform.dart';
import 'package:lifeclient/product/package/file_picker/document_platform_io.dart'
    if (dart.library.js_interop) 'package:lifeclient/product/package/file_picker/document_platform_web.dart';
import 'package:lifeclient/product/package/file_picker/file_extension_enum.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';

@immutable
final class FilePickerManager {
  const FilePickerManager._();

  static const DocumentPlatform platform = PlatformDocument();

  static Future<PickedDocument?> pickFile({
    List<FileExtensionEnum> allowedExtensions =
        DefaultFileExtension.documentExtensionList,
  }) async {
    try {
      return await platform.pick(
        allowedExtensions.map((e) => e.name).toList(),
      );
    } on Object catch (_) {
      // File picking failed, return null
      return null;
    }
  }
}
