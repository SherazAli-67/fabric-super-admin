import '../constants/app_icons_path.dart';

class CategoryPictures {
  final String imageUrl;
  final String createdAt;
  final bool isDisabled;
  String? pictureCode;
  CategoryPictures({required this.imageUrl, required this.createdAt, this.isDisabled = false, this.pictureCode});

  Map<String, dynamic> toMap() {
    return {
      'image': imageUrl,
      'createdAt': createdAt,
      'isDisabled': isDisabled,
      'pictureCode' : pictureCode
    };
  }

  factory CategoryPictures.fromMap(Map<String, dynamic> map) {
    return CategoryPictures(
      imageUrl: map['image'] ?? imageURL,
      createdAt: map['createdAt'] ?? DateTime.now().toString(),
      isDisabled: map['isDisabled'] ?? false,
      pictureCode: map['pictureCode'] ??''
    );
  }
}