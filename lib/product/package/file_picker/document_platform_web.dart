import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/file_picker/document_platform.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';
import 'package:url_launcher/url_launcher.dart';

final class PlatformDocument implements DocumentPlatform {
  const PlatformDocument();

  /// `CustomStorageService.uploadFile` only takes a `dart:io` `File`; web
  /// upload waits for a bytes variant in life_shared (WEB-40, #513).
  @override
  bool get isUploadSupported => false;

  @override
  Future<PickedDocument?> pick(List<String> allowedExtensions) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
      // Without it the plugin returns a base64 data url instead of a blob url,
      // and browsers block opening data urls in a tab.
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    final path = file.path;
    if (path == null || path.isEmpty) return null;
    return PickedDocument(path: path, name: file.name, size: file.size);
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
  }) async => const FirebaseFailure(
    StorageError.unknown,
    message: 'Document upload is not supported on web',
  );
}
