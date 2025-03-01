import 'package:fabric_admin/src/constants/app_icons_path.dart';

class CategoryModel {
  String imageUrl;
  final String categoryCode;
  final String title;
  final String createdAt;

  CategoryModel({
    required this.imageUrl,
    required this.categoryCode,
    required this.title,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'imageURL': imageUrl,
      'categoryCode': categoryCode,
      'title': title,
      'createdAt': createdAt
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
        imageUrl: map['imageURL'] ?? imageURL,
        categoryCode: map['categoryCode'] ?? '',
        title: map['title'] ?? '',
        createdAt: map['createdAt'] ?? '');
  }
}
