@TestOn('browser')
library;

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/file_picker/document_handler_web.dart';
import 'package:lifeclient/product/package/file_picker/file_picker_manager.dart';
import 'package:lifeclient/product/package/photo_picker/photo_pick_support_web.dart';
import 'package:lifeclient/product/model/picked_item.dart';

final class _RecordingStorage implements CustomStorageService {
  _RecordingStorage([this.failure]);

  final StorageError? failure;
  int calls = 0;
  RootStorageName? root;
  String? key;
  Uint8List? bytes;
  StorageTypes? type;
  FileSizes? size;

  @override
  Future<StorageResult<String>> uploadFileBytes({
    required RootStorageName root,
    required String key,
    required Uint8List fileBytes,
    StorageTypes type = StorageTypes.image,
    FileSizes size = FileSizes.medium,
  }) async {
    calls++;
    this.root = root;
    this.key = key;
    bytes = fileBytes;
    this.type = type;
    this.size = size;
    final error = failure;
    if (error != null) return FirebaseFailure(error);
    return FirebaseSuccess('${root.name}/$key');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      fail('unexpected storage call: ${invocation.memberName}');
}

Future<StorageResult<String>> _upload(
  _RecordingStorage storage, {
  Uint8List? bytes,
}) => const PlatformDocumentHandler().upload(
  PickedDocument(path: 'blob:a', name: 'a.pdf', size: 3, bytes: bytes),
  storage: storage,
  root: RootStorageName.scholarship,
  key: 'key',
  size: FileSizes.small,
);

void main() {
  test('web upload hands the picked bytes to life_shared', () async {
    final storage = _RecordingStorage();
    final bytes = Uint8List.fromList([1, 2, 3]);

    final result = await _upload(storage, bytes: bytes);

    expect(result.dataOrNull, 'scholarship/key');
    expect(storage.bytes, same(bytes));
    expect(storage.root, RootStorageName.scholarship);
    expect(storage.key, 'key');
    expect(storage.type, StorageTypes.pdf);
    expect(storage.size, FileSizes.small);
  });

  for (final error in [StorageError.sizeLimit, StorageError.unauthorized]) {
    test('web upload surfaces the ${error.name} failure unchanged', () async {
      final result = await _upload(
        _RecordingStorage(error),
        bytes: Uint8List(3),
      );

      expect(
        result,
        isA<FirebaseFailure<String, StorageError>>().having(
          (failure) => failure.error,
          'error',
          error,
        ),
      );
    });
  }

  test('a document without bytes fails before reaching storage', () async {
    final storage = _RecordingStorage();

    final result = await _upload(storage);

    expect(storage.calls, 0);
    expect(
      result,
      isA<FirebaseFailure<String, StorageError>>().having(
        (failure) => failure.error,
        'error',
        StorageError.noFile,
      ),
    );
  });

  test('the real web wiring keeps document forms on', () {
    expect(FilePickerManager.isUploadSupported, isTrue);
  });

  test('web has no lost camera session to recover', () async {
    expect(
      await const PlatformPhotoPickSupport().retrieveLostData(ImagePicker()),
      isNull,
    );
  });
}
