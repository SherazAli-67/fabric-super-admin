import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fabric_admin/src/model/redwood_category.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/strings.dart';
import '../../model/category_pictures.dart';
import '../../utils/utility.dart';
part 'categories_state.dart';
class CategoriesCubit extends Cubit<CategoriesState>{
  CategoriesCubit() : super(CategoriesInitialState());

  Future<void> selectImageFromGallery()async{
    emit(SelectingImageFromGallery());
    ImagePicker imagePicker = ImagePicker();

    XFile? selectedImage = await imagePicker.pickImage(source: ImageSource.gallery);
    if(selectedImage != null){
      emit(SelectedImageFromGallery(selectedImage: selectedImage));
    }else{
      emit(SelectingImageFromGallery());
    }
  }

  Future<void> addNewCategory({required String categoryTitle, required String categoryCode, required File imageFile, String? parentCategoryDocID}) async {
    emit(UploadingImage());
    try{
      final storageRef = FirebaseStorage.instance.ref().child('images/${DateTime.now().millisecondsSinceEpoch}.jpg');
      // Upload the image to Firebase Storage
      await storageRef.putFile(imageFile);
      // Get the download URL for the uploaded image
      final downloadUrl = await storageRef.getDownloadURL();

      // const downloadUrl = 'https://images.unsplash.com/photo-1549648183-6f3ef2c6d21e?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NDB8fEN1cnRhaW5zfGVufDB8fDB8fHww';
      final categoriesRef = FirebaseFirestore.instance.collection(categoriesCollection);
      String createdAt = DateTime.now().toString();
      String docID = DateTime.now().millisecondsSinceEpoch.toString();
      CategoryModel category = CategoryModel(
          imageUrl: downloadUrl,
          categoryCode: categoryCode,
          title: categoryTitle,
          createdAt: createdAt,
          categoryID: docID
      );
      if(parentCategoryDocID != null){
        await categoriesRef.doc(parentCategoryDocID).collection(categoriesCollection).doc(docID).set(category.toMap());
      }else{
        await categoriesRef.doc(docID).set(category.toMap());
      }
      emit(UploadedCategory());
    }catch(e){
      String errorMessage = e.toString();
      if(e is FirebaseException){
        errorMessage = e.message!;
      }else if(e is PlatformException){
        errorMessage = e.message!;
      }
      emit(CategoryUploadingFailed(errorMessage: errorMessage));
    }
  }

  Future<void> updateParentCategory({required CategoryModel category, required bool isImageUpdated,}) async {
    try{
      /*if(isImageUpdated){
        emit(CategoryUpdating());
        debugPrint("Image is updated: $isImageUpdated, and docID: ${category.categoryID}");
        final storageRef = FirebaseStorage.instance.ref().child('images/${DateTime.now().millisecondsSinceEpoch}.jpg');
        // Upload the image to Firebase Storage
        await storageRef.putFile(File(category.imageUrl));
        // Get the download URL for the uploaded image
        String url = await storageRef.getDownloadURL();
        category.imageUrl = url;
      }*/

      await FirebaseFirestore.instance
          .collection(categoriesCollection)
          .doc(category.categoryID)
          .update(category.toMap());
      emit(CategoryUpdated(updatedImageUrl: category.imageUrl, updatedTitle: category.title, updatedCode: category.categoryCode));

      debugPrint("Updating from cubit");
    }catch(e){
      String errorMessage = e.toString();
      if(e is FirebaseException){
        errorMessage = e.message!;
      }else if(e is PlatformException){
        errorMessage = e.message!;
      }

      debugPrint("Error found: $errorMessage");
      emit(CategoryUpdatedFailed(errorMessage: errorMessage));
    }
  }

  Future<void> updateChildCategoryCategory({required String parentCatDocID, required CategoryModel childCategory, required bool isImageUpdated,}) async {
    try{
      if(isImageUpdated){
        emit(CategoryUpdating());
        debugPrint("Image is updated: $isImageUpdated, and docID: ${childCategory.categoryID}");
        final storageRef = FirebaseStorage.instance.ref().child('images/${DateTime.now().millisecondsSinceEpoch}.jpg');
        // Upload the image to Firebase Storage
        await storageRef.putFile(File(childCategory.imageUrl));
        // Get the download URL for the uploaded image
        String url = await storageRef.getDownloadURL();
        childCategory.imageUrl = url;
      }

      await FirebaseFirestore.instance
          .collection(categoriesCollection)
          .doc(parentCatDocID).collection(categoriesCollection).doc(childCategory.categoryID)
          .update(childCategory.toMap());
      emit(CategoryUpdated(updatedImageUrl: childCategory.imageUrl, updatedTitle: childCategory.title, updatedCode: childCategory.categoryCode));
    }catch(e){
      String errorMessage = e.toString();
      if(e is FirebaseException){
        errorMessage = e.message!;
      }else if(e is PlatformException){
        errorMessage = e.message!;
      }

      debugPrint("Error found: $errorMessage");
      emit(CategoryUpdatedFailed(errorMessage: errorMessage));
    }
  }


  Future<void> uploadingCategoryPictures({required String parentCatDocID, required String categoryDocID, required String categoryTitle}) async {
    try{

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.media,
        allowMultiple: true
      );
      if (result != null) {
        emit(UploadingCategoryPictures());
        List<File> files = result.paths.map((path) => File(path!)).toList();
        List<CategoryPictures> pictures = [];
      /*  List<String> urls = [
          'https://plus.unsplash.com/premium_photo-1674567529920-1c424893626b?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NDF8fEN1cnRhaW5zfGVufDB8fDB8fHww',
          'https://images.unsplash.com/photo-1488745216254-5a9c136b05ff?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NTV8fEN1cnRhaW5zfGVufDB8fDB8fHww',
          'https://images.unsplash.com/photo-1628428988888-8a8e1c47ca9e?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NzF8fEN1cnRhaW5zfGVufDB8fDB8fHww'
        ];*/
        // Upload the image to Firebase Storage
        for (var file in files) {
          DateTime createAt = DateTime.now();
          final storageRef = FirebaseStorage.instance.ref().child('$categoryTitle/${createAt.millisecondsSinceEpoch}.jpg');
          await storageRef.putFile(file);
          final downloadUrl = await storageRef.getDownloadURL();
          pictures.add(CategoryPictures(imageUrl: downloadUrl, createdAt: createAt.toString()));
        }
        final categoriesRef = FirebaseFirestore.instance
            .collection(categoriesCollection)
            .doc(parentCatDocID)
            .collection(categoriesCollection);
        for (var element in pictures) {
          categoriesRef.doc(categoryDocID).collection(categoryPicturesCollection).add(element.toMap());
        }


        emit(UploadedCategoryPictures());
      } else {
        // User canceled the picker
      }

    }catch(e){
      String errorMessage = e.toString();
      if(e is FirebaseException){
        errorMessage = e.message!;
      }else if(e is PlatformException){
        errorMessage = e.message!;
      }

      emit(CategoryPicturesUploadingFailed(errorMessage: errorMessage));
    }
  }

  void setToInitState(){
    emit(CategoriesInitialState());
  }

  void deleteChildCategoryPicture({required String parentCatDocID, required String childCatDocID, required pictureDocID})async{
    await FirebaseFirestore.instance
        .collection(categoriesCollection)
        .doc(parentCatDocID)
        .collection(categoriesCollection)
        .doc(childCatDocID)
        .collection(categoryPicturesCollection)
        .doc(pictureDocID)
        .delete();
  }

  void editPictureOfCategory({required String parentCatDocID, required String childCatDocID, required pictureDocID, required String categoryTitle})async{
    ImagePicker imagePicker = ImagePicker();

    XFile? selectedImage = await imagePicker.pickImage(source: ImageSource.gallery);
    if(selectedImage != null){
      emit(UpdatingCategoryPicture());
      try{
        final storageRef = FirebaseStorage.instance.ref().child('$categoryTitle/${DateTime.now().millisecondsSinceEpoch}.jpg');
        // Upload the image to Firebase Storage
        await storageRef.putFile(File(selectedImage.path));

        // Get the download URL for the uploaded image
        final downloadUrl = await storageRef.getDownloadURL();
        // String createdAt = DateTime.now().toString();
        await FirebaseFirestore.instance
            .collection(categoriesCollection)
            .doc(parentCatDocID)
            .collection(categoriesCollection)
            .doc(childCatDocID)
            .collection(categoryPicturesCollection)
            .doc(pictureDocID).update({"image" : downloadUrl});
        emit(UpdatedCategoryPicture());
      }catch(e){
        emit(UpdatingCategoryPictureFailed(errorMessage: e.toString()));
      }
    }
  }

  void disablePicture({required String parentCatDocID, required String childCategoryDocID, required pictureDocID, required bool setDisable, required BuildContext context, showSnackBar = true})async{
    await FirebaseFirestore.instance
        .collection(categoriesCollection)
        .doc(parentCatDocID)
        .collection(categoriesCollection)
        .doc(childCategoryDocID)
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

  void deleteChildCategory({required String categoryTitle, required String categoryID, required String parentCatID})async{
    emit(DeletingCategory());
    await FirebaseFirestore.instance
        .collection(categoriesCollection)
        .doc(parentCatID)
        .collection(categoriesCollection)
        .doc(categoryID)
        .delete();
    emit(CategoryDeleted());
  }
}