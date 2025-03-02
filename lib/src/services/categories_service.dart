import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fabric_admin/src/constants/strings.dart';
import 'package:fabric_admin/src/model/redwood_category.dart';
import 'package:fabric_admin/src/model/sub_category_model.dart';

class CategoriesService {
  static Stream<List<CategoryModel>> getParentCategories(){
    return FirebaseFirestore.instance
        .collection(categoriesCollection)
        .snapshots().map((snapshot)=> snapshot.docs.map((doc)=> CategoryModel.fromMap(doc.data())).toList());
  }

  static Stream<List<CategoryModel>> getCategoriesByDocID({required String parentCatDocID}){
    return FirebaseFirestore.instance
        .collection(categoriesCollection)
        .doc(parentCatDocID)
        .collection(categoriesCollection)
        .snapshots().map((snapshot)=> snapshot.docs.map((doc)=> CategoryModel.fromMap(doc.data())).toList());
  }

  static Future<void> deleteParentCategory({required String categoryDocID}) async{
    FirebaseFirestore.instance
        .collection(categoriesCollection).doc(categoryDocID).delete();
  }

  static Stream<CategoryModel> getParentCategoryByID({required String docID}){
    return FirebaseFirestore.instance
        .collection(categoriesCollection)
        .doc(docID)
        .snapshots()
        .map((snapshot) => CategoryModel.fromMap(snapshot.data()!));
  }

  static Stream<List<SubCategoryModel>> getSubCategories({required String parentCatDocID, required String childCatDocID}){

  }
}