class SubCategoryModel {
  final String title;
  final String code;
  final String createdAt;
  final String docID;
  SubCategoryModel({required this.title, required this.code,required this.createdAt, required this.docID});

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'createdAt': createdAt,
      'code': code,
      'docID' : docID
    };
  }

  factory SubCategoryModel.fromMap(Map<String, dynamic> map) {
    return SubCategoryModel(
      title: map['title'] ?? '',
      createdAt: map['createdAt'] ??'',
      code: map['code'] ?? '',
      docID: map['docID']
    );
  }
}