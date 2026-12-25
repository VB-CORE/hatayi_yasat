import 'package:flutter/widgets.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/model/picked_item.dart';
import 'package:lifeclient/product/package/file_picker/document_handler.dart';

final class FakeDocumentHandler implements DocumentHandler {
  FakeDocumentHandler({required this.isUploadSupported});

  @override
  final bool isUploadSupported;

  int uploadCalls = 0;

  @override
  Future<PickedDocument?> pick(List<String> allowedExtensions) async => null;

  @override
  Future<void> preview(BuildContext context, PickedDocument document) async {}

  @override
  Future<StorageResult<String>> upload(
    PickedDocument document, {
    required CustomStorageService storage,
    required RootStorageName root,
    required String key,
    required FileSizes size,
  }) async {
    uploadCalls++;
    return const FirebaseFailure(StorageError.unknown);
  }
}
