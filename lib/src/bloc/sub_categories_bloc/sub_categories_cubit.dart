import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/strings.dart';
import '../../model/category_pictures.dart';
import '../../model/sub_category_model.dart';
import '../../utils/utility.dart';

part 'sub_categories_state.dart';
class SubCategoriesCubit extends Cubit<SubCategoriesState>{
  SubCategoriesCubit() : super(SubCategoriesInitialState());

  void onCreateNewSubCategory(
      {
        required String parentCategoryDocID,
        required String childCategoryDocID,
        required SubCategoryModel subCategory,
      }) async {
    CollectionReference subCatCollectionRef = FirebaseFirestore.instance
        .collection(categoriesCollection)
        .doc(parentCategoryDocID)
        .collection(categoriesCollection)
        .doc(childCategoryDocID)
        .collection(subCategoriesCollection);
    try{
      emit(CreatingSubCategory());
      await subCatCollectionRef.doc(subCategory.docID).set(subCategory.toMap());
      emit(CreatedSubCategory());
    }catch(e){
      String errorMessage = e.toString();
      if(e is FirebaseException){
        errorMessage = e.message!;
      }else if(e is PlatformException){
        errorMessage = e.message!;
      }

      emit(CreatingSubCategoryFailed(errorMessage: errorMessage));
    }
  }

  void onDeleteSubCategoryClick({
    required String parentCategoryDocID,
    required String childCategoryDocID, required String subCategoryDocID})async{
    DocumentReference subCatCollectionRef = FirebaseFirestore.instance
        .collection(categoriesCollection)
        .doc(parentCategoryDocID)
        .collection(categoriesCollection)
        .doc(childCategoryDocID)
        .collection(subCategoriesCollection)
        .doc(subCategoryDocID);
    await subCatCollectionRef.delete();
  }

  void updateSelectedImage({required String imageUrl}){
    emit(SelectedImage(imageUrl: imageUrl));
  }

  void deleteCategoryPicture({
    required String parentCategoryDocID,
    required String childCategoryDocID,
    required subCategoryDocID,
    required String pictureDocID,
  }) async {
    await FirebaseFirestore.instance
        .collection(categoriesCollection)
        .doc(parentCategoryDocID)
        .collection(categoriesCollection)
        .doc(childCategoryDocID)
        .collection(subCategoriesCollection)
        .doc(subCategoryDocID)
        .collection(categoryPicturesCollection)
        .doc(pictureDocID)
        .delete();
  }

  void editPictureOfCategory({
    required String parentCategoryDocID,
    required String childCategoryDocID,
    required subCategoryDocID,
    required String pictureDocID,
  }) async {
    ImagePicker imagePicker = ImagePicker();
    XFile? selectedImage = await imagePicker.pickImage(source: ImageSource.gallery);
    if(selectedImage != null){
      emit(UpdatingSubCatPicture());
      final storageRef = FirebaseStorage.instance.ref().child('$subCategoryDocID/${DateTime.now().millisecondsSinceEpoch}.jpg');
      // Upload the image to Firebase Storage
      await storageRef.putFile(File(selectedImage.path));

      // Get the download URL for the uploaded image
      final downloadUrl = await storageRef.getDownloadURL();
      // final downloadUrl = 'https://images.unsplash.com/photo-1519961655809-34fa156820ff?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTR8fEN1cnRhaW5zfGVufDB8fDB8fHww';
      try{


        await FirebaseFirestore.instance
            .collection(categoriesCollection)
            .doc(parentCategoryDocID)
            .collection(categoriesCollection)
            .doc(childCategoryDocID)
            .collection(subCategoriesCollection)
            .doc(subCategoryDocID)
            .collection(categoryPicturesCollection)
            .doc(pictureDocID)
            .update({"image" : downloadUrl});
        emit(UpdatedSubCatPicture());
      }catch(e){
        emit(UpdatingSubCatPictureFailed(errorMessage: e.toString()));
      }
    }
  }

  void disablePicture({
    required String parentCategoryDocID,
    required String childCategoryDocID,
    required subCategoryDocID,
    required String pictureDocID,
    required bool setDisable,
    required BuildContext context,
    showSnackBar = true,
  }) async {
    await FirebaseFirestore.instance
        .collection(categoriesCollection)
        .doc(parentCategoryDocID)
        .collection(categoriesCollection)
        .doc(childCategoryDocID)
        .collection(subCategoriesCollection)
        .doc(subCategoryDocID)
        .collection(categoryPicturesCollection)
        .doc(pictureDocID)
        .update({'isDisabled' : setDisable});
    if(showSnackBar){
      if(setDisable){
        Utility.displaySuccessErrorSnackBar(context: context, title: "Visibility Disabled!", successMessage: "Picture visibility set to Disable", isError: false);
      }else{
        Utility.displaySuccessErrorSnackBar(context: context, title: "Visibility Enabled!", successMessage: "Picture visibility enabled", isError: false);
      }
    }
  }

  Future<void> uploadingCategoryPictures({
    required String parentCategoryDocID,
    required String childCategoryDocID,
    required subCategoryDocID,
  }) async {

    try{

      FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.media,
          allowMultiple: true
      );
      if (result != null) {
        debugPrint("Uploading pictures");
        emit(UploadingSubCategoryPictures());
        List<File> files = result.paths.map((path) => File(path!)).toList();
        List<CategoryPictures> pictures = [];

        /*List<String> urls = [
          'https://images.unsplash.com/photo-1588999385528-cdeb62d17772?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MjB8fFdpbmRvd3MlMjBjdXJ0YWlufGVufDB8fDB8fHww',
          'https://images.unsplash.com/photo-1631783835620-015f3e3e9609?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTJ8fFdpbmRvd3MlMjBjdXJ0YWlufGVufDB8fDB8fHww',
          'https://images.unsplash.com/photo-1577926866949-c1ed2147d862?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTB8fFdpbmRvd3MlMjBjdXJ0YWlufGVufDB8fDB8fHww',
          'https://images.unsplash.com/photo-1539011795863-ad81f851fd47?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8N3x8V2luZG93cyUyMGN1cnRhaW58ZW58MHx8MHx8fDA%3D',
          'https://images.unsplash.com/photo-1660226817472-2c73d49c6dd3?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8V2luZG93cyUyMGN1cnRhaW58ZW58MHx8MHx8fDA%3D'
        ];*/
        // Upload the image to Firebase Storage
        for (var file in files) {
          DateTime createAt = DateTime.now();
          final storageRef = FirebaseStorage.instance.ref().child('$subCategoryDocID/${createAt.millisecondsSinceEpoch}.jpg');
          await storageRef.putFile(file);
          final downloadUrl = await storageRef.getDownloadURL();
          pictures.add(CategoryPictures(imageUrl: downloadUrl, createdAt: createAt.toString()));
        }
        final categoriesRef = FirebaseFirestore.instance
            .collection(categoriesCollection)
            .doc(parentCategoryDocID)
            .collection(categoriesCollection)
            .doc(childCategoryDocID)
            .collection(subCategoriesCollection);
        for (var element in pictures) {
          categoriesRef.doc(subCategoryDocID).collection(categoryPicturesCollection).add(element.toMap());
        }

        emit(UploadedSubCategoryPictures());
      }

    }catch(e){
      String errorMessage = e.toString();
      if(e is FirebaseException){
        errorMessage = e.message!;
      }else if(e is PlatformException){
        errorMessage = e.message!;
      }

      emit(UploadingSubCategoryPicturesFailed(errorMessage: errorMessage));
    }
  }

  void deleteCategory({
    required String parentCategoryDocID,
    required String childCategoryDocID,
    required String subCategoryID,
  }) async {
    emit(DeletingSubCategory());
    await FirebaseFirestore.instance
        .collection(categoriesCollection)
        .doc(parentCategoryDocID)
        .collection(categoriesCollection)
        .doc(childCategoryDocID)
        .collection(subCategoriesCollection)
        .doc(subCategoryID).delete();
    emit(SubCategoryDeleted());
  }

  Future<void> updateSubCategory({
    required String updatedCategoryTitle,
    required updatedCategoryCode,
    required String parentCategoryDocID,
    required String childCatDocID,
    required String subCategoryDocID,
      }) async {
    try{
      emit(SubCategoryUpdating());
      await FirebaseFirestore.instance
          .collection(categoriesCollection)
          .doc(parentCategoryDocID)
          .collection(categoriesCollection)
          .doc(childCatDocID)
          .collection(subCategoriesCollection)
          .doc(subCategoryDocID)
          .update({
        'title': updatedCategoryTitle,
        'code': updatedCategoryCode,
      });
      debugPrint("Updated SUbCategory");
      emit(SubCategoryUpdated(updatedTitle: updatedCategoryTitle, updatedCode: updatedCategoryCode));
    }catch(e){
      debugPrint("SubCategory Updating Failed: ${e.toString()}");
      String errorMessage = e.toString();
      if(e is FirebaseException){
        errorMessage = e.message!;
      }else if(e is PlatformException){
        errorMessage = e.message!;
      }
      emit(SubCategoryUpdatedFailed(errorMessage: errorMessage));
    }
  }
}