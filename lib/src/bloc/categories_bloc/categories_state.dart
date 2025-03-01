part of 'categories_cubit.dart';
abstract class CategoriesState extends Equatable{}

class CategoriesInitialState extends CategoriesState{
  @override
  List<Object?> get props => [];
}

class SelectingImageFromGallery extends CategoriesState{
  @override
  List<Object?> get props => [];
}

class SelectedImageFromGallery extends CategoriesState{
  final XFile? selectedImage;

  SelectedImageFromGallery({required this.selectedImage});
  @override
  List<Object?> get props => [selectedImage];
}


class UploadingImage extends CategoriesState{
  @override
  List<Object?> get props => [];
}

class UploadingCategory extends CategoriesState{
  @override
  List<Object?> get props => [];
}

class UploadedCategory extends CategoriesState{
  @override
  List<Object?> get props => [];
}


class CategoryUploadingFailed extends CategoriesState{
  final String errorMessage;

  CategoryUploadingFailed({required this.errorMessage});
  @override
  List<Object?> get props => [errorMessage];
}

class UploadingCategoryPictures extends CategoriesState{
  UploadingCategoryPictures();
  @override
  List<Object?> get props => [];
}

class UploadedCategoryPictures extends CategoriesState{
  UploadedCategoryPictures();
  @override
  List<Object?> get props => [];
}

class CategoryPicturesUploadingFailed extends CategoriesState{
  final String errorMessage;

  CategoryPicturesUploadingFailed({required this.errorMessage});
  @override
  List<Object?> get props => [errorMessage];
}

class DeletingCategory extends CategoriesState{
  @override
  List<Object?> get props => [];
}

class CategoryDeleted extends CategoriesState{
  @override
  List<Object?> get props => [];
}

class CategoryUpdating extends CategoriesState{
  @override
  List<Object?> get props => [];
}

class CategoryUpdated extends CategoriesState{
  final String updatedImageUrl;
  final String updatedTitle;
  final String updatedCode;
  CategoryUpdated({required this.updatedImageUrl, required this.updatedTitle, required this.updatedCode});
  @override
  List<Object?> get props => [];
}

class CategoryUpdatedFailed extends CategoriesState{
  final String errorMessage;

  CategoryUpdatedFailed({required this.errorMessage});
  @override
  List<Object?> get props => [];
}

class UpdatingCategoryPicture extends CategoriesState{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class UpdatedCategoryPicture extends CategoriesState{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class UpdatingCategoryPictureFailed extends CategoriesState{
  final String errorMessage;

  UpdatingCategoryPictureFailed({required this.errorMessage});
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

