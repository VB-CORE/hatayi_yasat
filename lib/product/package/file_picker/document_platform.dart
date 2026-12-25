import 'package:flutter/widgets.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';

/// Document operations that differ between mobile and web.
abstract interface class DocumentPlatform {
  /// False where [upload] always fails; check it before any other upload of the
  /// same form, otherwise those files are left orphaned in Storage.
  bool get isUploadSupported;

  Future<PickedDocument?> pick(List<String> allowedExtensions);

  Future<void> preview(BuildContext context, PickedDocument document);

  /// Returns the storage path, not a download url.
  Future<StorageResult<String>> upload(
    PickedDocument document, {
    required CustomStorageService storage,
    required RootStorageName root,
    required String key,
    required FileSizes size,
  });
}
