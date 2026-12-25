import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/features/sub_feature/forms/merchant_application/model/merchant_photo.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';
import 'package:lifeclient/product/utility/extension/file_size_extension.dart';

PickedDocument _document(int size) =>
    PickedDocument(path: '/tmp/a.pdf', name: 'a.pdf', size: size);

void main() {
  group('PickedFile.fits', () {
    for (final limit in FileSizes.values) {
      test('${limit.name} accepts the exact limit, rejects one byte more', () {
        expect(_document(limit.toByte).fits(limit), isTrue);
        expect(_document(limit.toByte + 1).fits(limit), isFalse);
      });
    }

    test('photo size is its byte count', () {
      expect(PickedPhoto(Uint8List(42)).size, 42);
    });
  });

  test('exceedsUploadLimit uses the large limit', () {
    expect(_document(FileSizes.large.toByte).exceedsUploadLimit, isFalse);
    expect(_document(FileSizes.large.toByte + 1).exceedsUploadLimit, isTrue);
    expect(FileSizeX.uploadLimitLabel, '1');
  });

  test('two picks of the same photo stay different values', () {
    final first = MerchantPhotoFile(PickedPhoto(Uint8List(3)));
    final second = MerchantPhotoFile(PickedPhoto(Uint8List(3)));

    expect(first, isNot(second));
    expect(first, MerchantPhotoFile(first.file));
  });
}
