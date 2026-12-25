@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/file_picker/document_platform_web.dart';
import 'package:lifeclient/product/package/photo_picker/photo_pick_platform_web.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';

final class _UnusedStorage implements CustomStorageService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      fail('web must not reach storage: ${invocation.memberName}');
}

void main() {
  test('document upload reports a failure instead of throwing', () async {
    final result = await const PlatformDocument().upload(
      const PickedDocument(path: 'blob:a', name: 'a.pdf', size: 10),
      storage: _UnusedStorage(),
      root: RootStorageName.scholarship,
      key: 'key',
      size: FileSizes.small,
    );

    expect(const PlatformDocument().isUploadSupported, isFalse);
    expect(result, isA<FirebaseFailure<String, StorageError>>());
  });

  test('web has no lost camera session to recover', () async {
    expect(
      await const PlatformPhotoPick().retrieveLostData(ImagePicker()),
      isNull,
    );
  });
}
