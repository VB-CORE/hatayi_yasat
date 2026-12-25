import 'package:flutter/foundation.dart';
import 'package:life_shared/life_shared.dart';

/// A user picked file that carries no `dart:io` type, so the same value works
/// on mobile and web. Instances compare by identity, like `File` does; the
/// content must not end up in an `Equatable` comparison.
@immutable
sealed class PickedFile {
  const PickedFile();

  int get size;

  bool fits(FileSizes limit) => size <= limit.toByte;
}

/// Cropped and compressed photo, ready to preview and upload.
final class PickedPhoto extends PickedFile {
  const PickedPhoto(this.bytes);

  final Uint8List bytes;

  @override
  int get size => bytes.length;
}

/// Document whose content stays on disk (mobile) or in the browser (web).
final class PickedDocument extends PickedFile {
  const PickedDocument({
    required this.path,
    required this.name,
    required this.size,
  });

  /// File system path on mobile, `blob:` url on web.
  final String path;
  final String name;

  @override
  final int size;
}
