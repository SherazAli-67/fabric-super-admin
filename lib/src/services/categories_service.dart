import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fabric_admin/src/constants/strings.dart';
import 'package:fabric_admin/src/model/redwood_category.dart';

class CategoriesService {
  static Stream<List<CategoryModel>> getCategoriesByDocID({required String parentCatDocID}){
    return FirebaseFirestore.instance
        .collection(categoriesCollection)
        .doc(parentCatDocID)
        .collection(categoriesCollection)
        .snapshots().map((snapshot)=> snapshot.docs.map((doc)=> CategoryModel.fromMap(doc.data())).toList());
  }
}