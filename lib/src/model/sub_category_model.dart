class SubCategoryModel {
  final String title;
  final String code;
  final String createdAt;
  SubCategoryModel({required this.title, required this.code,required this.createdAt});

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'createdAt': createdAt,
      'code': code,
    };
  }

  factory SubCategoryModel.fromMap(Map<String, dynamic> map) {
    return SubCategoryModel(
      title: map['title'] ?? '',
      createdAt: map['createdAt'] ??'',
      code: map['code'] ?? '',
    );
  }
}