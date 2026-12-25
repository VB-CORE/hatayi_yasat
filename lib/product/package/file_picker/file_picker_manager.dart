import 'package:flutter/material.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/model/picked_item.dart';
import 'package:lifeclient/product/package/file_picker/default_file_extension.dart';
import 'package:lifeclient/product/package/file_picker/document_handler.dart';
import 'package:lifeclient/product/package/file_picker/document_handler_io.dart'
    if (dart.library.js_interop) 'package:lifeclient/product/package/file_picker/document_handler_web.dart';
import 'package:lifeclient/product/package/file_picker/file_extension_enum.dart';

@immutable
final class FilePickerManager {
  const FilePickerManager._();

  static DocumentHandler _platform = const PlatformDocumentHandler();

  @visibleForTesting
  static void overridePlatform(DocumentHandler platform) =>
      _platform = platform;

  @visibleForTesting
  static void resetPlatform() => _platform = const PlatformDocumentHandler();

  /// False where [upload] always fails; check it before any other upload of the
  /// same form, otherwise those files are left orphaned in Storage.
  static bool get isUploadSupported => _platform.isUploadSupported;

  static Future<PickedDocument?> pickFile({
    List<FileExtensionEnum> allowedExtensions =
        DefaultFileExtension.documentExtensionList,
  }) async {
    try {
      return await _platform.pick(
        allowedExtensions.map((e) => e.name).toList(),
      );
    } on Object catch (_) {
      // File picking failed, return null
      return null;
    }
  }

  static Future<void> preview(BuildContext context, PickedDocument document) =>
      _platform.preview(context, document);

  /// Returns the storage path, not a download url.
  static Future<StorageResult<String>> upload(
    PickedDocument document, {
    required CustomStorageService storage,
    required RootStorageName root,
    required String key,
    required FileSizes size,
  }) => _platform.upload(
    document,
    storage: storage,
    root: root,
    key: key,
    size: size,
  );
}
