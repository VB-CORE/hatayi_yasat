@TestOn('browser')
library;

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
// The plugin does not export its platform interface.
// ignore: implementation_imports
import 'package:file_picker/src/platform/file_picker_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/file_picker/document_handler_web.dart';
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

final class _FakeFilePicker extends FilePickerPlatform {
  _FakeFilePicker(this.file);

  final PlatformFile file;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    void Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
    bool cancelUploadOnWindowBlur = true,
  }) async => FilePickerResult([
    // Like the browser plugin, the content is only read when asked for.
    PlatformFile(
      path: file.path,
      name: file.name,
      size: file.size,
      bytes: withData ? file.bytes : null,
    ),
  ]);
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

  test('web pick carries the file content', () async {
    final bytes = Uint8List.fromList([1, 2, 3]);
    final original = FilePickerPlatform.instance;
    addTearDown(() => FilePickerPlatform.instance = original);
    FilePickerPlatform.instance = _FakeFilePicker(
      PlatformFile(path: 'blob:a', name: 'a.pdf', size: 3, bytes: bytes),
    );

    final document = await const PlatformDocumentHandler().pick(['pdf']);

    expect(document?.bytes, same(bytes));
    expect(document?.name, 'a.pdf');
    expect(document?.size, 3);
  });

  test('web has no lost camera session to recover', () async {
    expect(
      await const PlatformPhotoPickSupport().retrieveLostData(ImagePicker()),
      isNull,
    );
  });
}
