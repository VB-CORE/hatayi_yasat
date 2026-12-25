import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';

extension FileSizeX on PickedFile {
  bool get exceedsUploadLimit => !fits(uploadLimit);

  static const FileSizes uploadLimit = FileSizes.large;

  static String get uploadLimitLabel => '${uploadLimit.kbValue ~/ 1000}';
}
