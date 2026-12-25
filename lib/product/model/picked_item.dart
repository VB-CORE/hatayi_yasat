import 'package:flutter/foundation.dart';
import 'package:life_shared/life_shared.dart';

/// A user picked file that carries no `dart:io` type, so the same value works
/// on mobile and web. Instances compare by identity, like `File` does; the
/// content must not end up in an `Equatable` comparison.
@immutable
sealed class PickedItem {
  const PickedItem();

  int get size;

  bool fits(FileSizes limit) => size <= limit.toByte;
}

/// Cropped and compressed photo, ready to preview and upload.
final class PickedPhoto extends PickedItem {
  const PickedPhoto(this.bytes);

  final Uint8List bytes;

  @override
  int get size => bytes.length;
}

/// Document whose content stays on disk (mobile) or in the browser (web).
final class PickedDocument extends PickedItem {
  const PickedDocument({
    required this.path,
    required this.name,
    required this.size,
    this.bytes,
  });

  /// File system path on mobile, `blob:` url on web.
  final String path;
  final String name;

  /// The content on web, where there is no file to upload. Null on mobile.
  final Uint8List? bytes;

  @override
  final int size;
}
