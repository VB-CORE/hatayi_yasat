import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/model/picked_item.dart';

extension FileSizeX on PickedItem {
  bool get exceedsUploadLimit => !fits(uploadLimit);

  static const FileSizes uploadLimit = FileSizes.large;

  static String get uploadLimitLabel => '${uploadLimit.kbValue ~/ 1000}';
}
