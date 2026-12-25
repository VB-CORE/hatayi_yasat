import 'package:flutter/widgets.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/model/picked_item.dart';

/// Document operations that differ between mobile and web.
abstract interface class DocumentHandler {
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
