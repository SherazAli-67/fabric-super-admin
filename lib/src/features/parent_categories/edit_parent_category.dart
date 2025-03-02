import 'dart:io';
import 'package:fabric_admin/src/features/widgets/cached_image.dart';
import 'package:fabric_admin/src/model/redwood_category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/categories_bloc/categories_cubit.dart';
import '../../constants/strings.dart';
import '../../utils/utility.dart';
import '../widgets/app_textfield.dart';
import '../widgets/loading_widget.dart';
import '../widgets/primary_btn.dart';

class EditParentCategory extends StatefulWidget{
  const EditParentCategory({super.key, required this.category,});
  final CategoryModel category;
  @override
  State<EditParentCategory> createState() => _EditParentCategoryState();
}

class _EditParentCategoryState extends State<EditParentCategory> {
  late TextEditingController categoryTitleController;
  late TextEditingController categoryCodeController;

  File? file;
  late Size size;
  @override
  void initState() {
    super.initState();
    categoryTitleController = TextEditingController(text: widget.category.title);
    categoryCodeController = TextEditingController(text: widget.category.categoryCode);

  }

  @override
  void dispose() {
    super.dispose();
    categoryTitleController.dispose();
    categoryCodeController.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // BlocProvider.of<CategoriesCubit>(context).setToInitState();
  }
  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
          child:  SizedBox(
            height: size.height*0.9,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if(Platform.isIOS)
                    IconButton(onPressed: ()=> Navigator.of(context).pop(), icon: const Icon(Icons.arrow_back_ios_rounded)),
                  BlocConsumer<CategoriesCubit, CategoriesState>(
                      builder: (BuildContext context, state) {
                        if(state is CategoryUpdating){
                          return Container(
                              alignment: Alignment.center,
                              width: double.infinity,
                              height: size.height*0.4,
                              margin: const EdgeInsets.all(15),
                              padding: const EdgeInsets.all(15),
                              child: const LoadingWidget(color: Colors.black,)
                          );
                        }
                        if(state is SelectedImageFromGallery){
                          file = File(state.selectedImage!.path);
                          return GestureDetector(
                            onTap: ()=> BlocProvider.of<CategoriesCubit>(context).selectImageFromGallery(),
                            child: Container(
                              alignment: Alignment.center,
                              height: size.height*0.5,
                              child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.file(File(state.selectedImage!.path), fit: BoxFit.cover,)
                              ),
                            ),
                          );
                        }
                        return GestureDetector(
                          onTap: ()=> BlocProvider.of<CategoriesCubit>(context).selectImageFromGallery(),
                          child: Container(
                            alignment: Alignment.center,
                            height: size.height*0.5,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedImage(imageUrl:widget.category.imageUrl, boxFit: BoxFit.cover,),
                            ),
                          ),
                        );
                      },
                      listener: (BuildContext context, state) {}),
                  const SizedBox(height: 20,),
                  buildTitleAndCodeWidget(),
                  const SizedBox(height: 20,),
                ],
              ),
            ),
          )
      ),
    );
  }

  BlocConsumer<CategoriesCubit, CategoriesState> buildTitleAndCodeWidget() {
    return BlocConsumer<CategoriesCubit, CategoriesState>(
      builder: (BuildContext context, state) {
        return  Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0),
          child: Column(
            children: [
              AppTextField(controller: categoryTitleController, hintText: "i.e Full", readOnly: state is UploadingImage || state is UploadedCategory,),
              const SizedBox(height: 20,),
              AppTextField(controller: categoryCodeController, hintText: "i.e FU", readOnly: state is UploadingImage || state is UploadedCategory,),
              const SizedBox(height: 40,),
              SizedBox(
                  height: 60,
                  width: double.infinity,
                  child: PrimaryBtn(btnText: 'Update', onTap: () {
                    String title = categoryTitleController.text.trim();
                    String description = categoryCodeController.text.trim();

                    if(title.isEmpty || description.isEmpty){
                      Utility.displaySuccessErrorSnackBar(context: context, title: missingInputFieldTitle, successMessage: missingInputFieldDescription, isError: true);
                      return;
                    }
                    CategoryModel category = CategoryModel(
                        imageUrl: file == null ? widget.category.imageUrl: file!.path,
                        categoryCode: description,
                        title: title,
                        createdAt:widget.category.createdAt,
                        categoryID: widget.category.categoryID
                    );
                    BlocProvider.of<CategoriesCubit>(context)
                        .updateParentCategory(
                      category: category,
                      isImageUpdated: file != null,
                    );
                  }, isLoading: state is CategoryUpdating || state is UploadingCategory || state is UploadingImage))
            ],
          ),
        );
      },
      listener: (BuildContext context, Object? state) {
        if(state is CategoryUpdated || state is UploadedCategory){
          categoryCodeController.clear();
          categoryTitleController.clear();
          file = null;

          Navigator.of(context).pop({"result" : state is CategoryUpdated ? {
            "imageUrl" : state.updatedImageUrl,
            "title" : state.updatedTitle,
            "code" : state.updatedCode,
          }: null});
        }else if(state is CategoryUpdatedFailed){
          Utility.displaySuccessErrorSnackBar(context: context, title: "Category updating failed", successMessage: "Failed to update category due to: ${state.errorMessage}", isError: true);
        }
      },
    );
  }

}