import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/model/picked_item.dart';
import 'package:lifeclient/product/package/file_picker/document_handler.dart';
import 'package:url_launcher/url_launcher.dart';

final class PlatformDocumentHandler implements DocumentHandler {
  const PlatformDocumentHandler();

  @override
  bool get isUploadSupported => true;

  @override
  Future<PickedDocument?> pick(List<String> allowedExtensions) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
      // Without it the plugin returns a base64 data url instead of a blob url,
      // and browsers block opening data urls in a tab. It also provides the
      // bytes that get uploaded.
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    final path = file.path;
    if (path == null || path.isEmpty) return null;
    return PickedDocument(
      path: path,
      name: file.name,
      size: file.size,
      bytes: file.bytes,
    );
  }

  /// The browser has its own PDF viewer, so the document opens in a new tab.
  @override
  Future<void> preview(BuildContext context, PickedDocument document) async {
    await launchUrl(Uri.parse(document.path), webOnlyWindowName: '_blank');
  }

  @override
  Future<StorageResult<String>> upload(
    PickedDocument document, {
    required CustomStorageService storage,
    required RootStorageName root,
    required String key,
    required FileSizes size,
  }) async {
    final bytes = document.bytes;
    if (bytes == null) return const FirebaseFailure(StorageError.noFile);
    return storage.uploadFileBytes(
      root: root,
      key: key,
      fileBytes: bytes,
      // What `uploadFile` defaults to on mobile.
      // ignore: avoid_redundant_argument_values
      type: StorageTypes.pdf,
      size: size,
    );
  }
}
