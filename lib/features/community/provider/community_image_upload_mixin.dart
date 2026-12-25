import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/core/dependency/index.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';
import 'package:uuid/uuid.dart';

mixin CommunityImageUploadMixin on ProjectDependencyMixin {
  Future<StorageResult<String>> uploadImage(PickedPhoto photo) {
    return storageService.uploadImage(
      root: RootStorageName.groups,
      key: const Uuid().v4(),
      fileBytes: photo.bytes,
    );
  }

  Future<void> discardImage(String? imageUrl) async {
    if (imageUrl == null) return;
    await storageService.deleteAssets(paths: [imageUrl]);
  }
}
