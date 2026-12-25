import 'package:equatable/equatable.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';

final class CreateGroupModel extends Equatable {
  const CreateGroupModel({
    required this.name,
    required this.category,
    this.description = '',
    this.coverImageFile,
  });

  final String name;
  final GroupCategoryModel category;
  final String description;
  final PickedPhoto? coverImageFile;

  @override
  List<Object?> get props => [name, category, description, coverImageFile];
}
