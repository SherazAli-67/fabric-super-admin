part of 'sub_categories_cubit.dart';
abstract class SubCategoriesState extends Equatable{}

class SubCategoriesInitialState extends SubCategoriesState{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class CreatingSubCategory extends SubCategoriesState{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class CreatedSubCategory extends SubCategoriesState{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class CreatingSubCategoryFailed extends SubCategoriesState{
  final String errorMessage;

  CreatingSubCategoryFailed({required this.errorMessage});
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class SelectedImage extends SubCategoriesState{
  final String imageUrl;

  SelectedImage({required this.imageUrl});
  @override
  // TODO: implement props
  List<Object?> get props => [imageUrl];
}


class UploadingSubCategoryPictures extends SubCategoriesState{
  @override
  List<Object?> get props => [];
}


class UploadedSubCategoryPictures extends SubCategoriesState{
  @override
  List<Object?> get props => [];
}

class UploadingSubCategoryPicturesFailed extends SubCategoriesState{
  final String errorMessage;

  UploadingSubCategoryPicturesFailed({required this.errorMessage});
  @override
  List<Object?> get props => [errorMessage];
}

class DeletingSubCategory extends SubCategoriesState{
  @override
  List<Object?> get props => [];
}

class SubCategoryDeleted extends SubCategoriesState{
  @override
  List<Object?> get props => [];
}


class SubCategoryUpdating extends SubCategoriesState{
  @override
  List<Object?> get props => [];
}

class SubCategoryUpdated extends SubCategoriesState{
  final String updatedTitle;
  final String updatedCode;
  SubCategoryUpdated({required this.updatedTitle, required this.updatedCode});
  @override
  List<Object?> get props => [];
}

class SubCategoryUpdatedFailed extends SubCategoriesState{
  final String errorMessage;

  SubCategoryUpdatedFailed({required this.errorMessage});
  @override
  List<Object?> get props => [];
}

class UpdatingSubCatPicture extends SubCategoriesState{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class UpdatedSubCatPicture extends SubCategoriesState{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class UpdatingSubCatPictureFailed extends SubCategoriesState{
  final String errorMessage;

  UpdatingSubCatPictureFailed({required this.errorMessage});
  @override
  // TODO: implement props
  List<Object?> get props => [];
}
