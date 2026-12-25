import 'package:equatable/equatable.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';

sealed class MerchantPhoto extends Equatable {
  const MerchantPhoto();
}

final class MerchantPhotoFile extends MerchantPhoto {
  const MerchantPhotoFile(this.file);

  final PickedPhoto file;

  @override
  List<Object?> get props => [file];
}

final class MerchantPhotoUrl extends MerchantPhoto {
  const MerchantPhotoUrl(this.url);

  final String url;

  @override
  List<Object?> get props => [url];
}
