import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/file_picker/document_platform.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';
import 'package:lifeclient/product/widget/dialog/pdf_preview_dialog_io.dart';

final class PlatformDocument implements DocumentPlatform {
  const PlatformDocument();

  @override
  bool get isUploadSupported => true;

  @override
  Future<PickedDocument?> pick(List<String> allowedExtensions) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (result == null || result.files.isEmpty) return null;
    final path = result.files.single.path;
    if (path == null || path.isEmpty) return null;
    return PickedDocument(
      path: path,
      name: path.split('/').last,
      size: await File(path).length(),
    );
  }

  @override
  Future<void> preview(BuildContext context, PickedDocument document) =>
      PdfPreviewDialog(file: File(document.path)).show(context);

  @override
  Future<StorageResult<String>> upload(
    PickedDocument document, {
    required CustomStorageService storage,
    required RootStorageName root,
    required String key,
    required FileSizes size,
  }) => storage.uploadFile(
    root: root,
    key: key,
    file: File(document.path),
    size: size,
  );
}
