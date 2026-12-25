@TestOn('vm')
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/file_picker/document_handler_io.dart';
import 'package:lifeclient/product/model/picked_item.dart';

final class _RecordingStorage implements CustomStorageService {
  File? file;
  String? path;
  FileSizes? size;
  StorageTypes? type;

  @override
  Future<StorageResult<String>> uploadFile({
    required RootStorageName root,
    required String key,
    required File? file,
    StorageTypes type = StorageTypes.pdf,
    FileSizes size = FileSizes.medium,
  }) async {
    this.file = file;
    this.size = size;
    this.type = type;
    path = '${root.name}/$key';
    return FirebaseSuccess(path!);
  }

  @override
  Future<StorageResult<String>> uploadImage({
    required RootStorageName root,
    required String key,
    required Uint8List fileBytes,
    StorageTypes type = StorageTypes.image,
  }) => throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'mobile upload hands the picked file to life_shared unchanged',
    () async {
      final storage = _RecordingStorage();

      final result = await const PlatformDocumentHandler().upload(
        const PickedDocument(path: '/tmp/a.pdf', name: 'a.pdf', size: 10),
        storage: storage,
        root: RootStorageName.scholarship,
        key: 'key',
        size: FileSizes.small,
      );

      expect(const PlatformDocumentHandler().isUploadSupported, isTrue);
      expect(result.dataOrNull, 'scholarship/key');
      expect(storage.file?.path, '/tmp/a.pdf');
      expect(storage.size, FileSizes.small);
      expect(storage.type, StorageTypes.pdf);
    },
  );
}
