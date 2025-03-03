import 'dart:io';
import 'package:fabric_admin/src/model/redwood_category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../bloc/categories_bloc/categories_cubit.dart';
import '../../constants/app_icons_path.dart';
import '../../constants/strings.dart';
import '../../constants/styles_colors.dart';
import '../../utils/utility.dart';
import '../widgets/app_textfield.dart';
import '../widgets/loading_widget.dart';
import '../widgets/primary_btn.dart';

class CreateNewCategoryPage extends StatefulWidget{
  const CreateNewCategoryPage({super.key, this.comingForUpdate = false, required this.parentCategoryDocID, this.childCategory});
  final bool comingForUpdate;
  final CategoryModel? childCategory;
  final String parentCategoryDocID;
  // final CategoryModel parentCategory;
  @override
  State<CreateNewCategoryPage> createState() => _CreateNewCategoryPageState();
}

class _CreateNewCategoryPageState extends State<CreateNewCategoryPage> {
  late TextEditingController categoryTitleController;
  late TextEditingController categoryCodeController;

  File? file;
  late Size size;
  @override
  void initState() {
    super.initState();
    categoryTitleController = TextEditingController();
    categoryCodeController = TextEditingController();

    if(widget.comingForUpdate){
      categoryTitleController.text = widget.childCategory!.title;
      categoryCodeController.text = widget.childCategory!.categoryCode;
    }
  }

  @override
  void dispose() {
    super.dispose();
    categoryTitleController.dispose();
    categoryCodeController.dispose();
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
      // BlocProvider.of<CategoriesCubit>(context).setToInitState();
  }
  @override
  Widget build(BuildContext context) {
    // debugPrint("ParentCatID: ${widget.parentCategoryDocID}");
    size = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: SizedBox(
          height: size.height*0.9,
          child: SingleChildScrollView(
            child: widget.comingForUpdate
                ? _buildUpdateWidget()
                :  Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if(Platform.isIOS)
                  IconButton(onPressed: ()=> Navigator.of(context).pop(), icon: const Icon(Icons.arrow_back_ios_rounded)),

                SizedBox(
                  height: size.height*0.5,
                  child: BlocConsumer<CategoriesCubit, CategoriesState>(
                    builder: (BuildContext context, state) {
                      if(state is SelectedImageFromGallery){
                        file = File(state.selectedImage!.path);
                        return Container(
                          alignment: Alignment.center,
                          height: size.height*0.5,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(File(state.selectedImage!.path), fit: BoxFit.cover,),
                          ),
                        );

                      }

                      return GestureDetector(
                        onTap: ()=> BlocProvider.of<CategoriesCubit>(context).selectImageFromGallery(),
                        child: Container(
                          alignment: Alignment.center,
                          width: double.infinity,
                          height: size.height*0.5,
                          margin: const EdgeInsets.all(15),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.green)
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset(icGallery, height: 75, colorFilter: const ColorFilter.mode(Colors.green, BlendMode.srcIn),),
                              const SizedBox(height: 10,),
                              const Text("Tap to Select a picture for category", style: mediumTextStyle,),
                              const SizedBox(height: 10,),
                            ],
                          ),
                        ),
                      );
                    },
                    listener: (BuildContext context, Object? state) {  },
                  ),
                ),
                const SizedBox(height: 10,),
                buildTitleAndCodeWidget(),
                const SizedBox(height: 10,),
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
                        child: PrimaryBtn(btnText: widget.comingForUpdate ? 'Update' : "Create Category", onTap: () {
                          String title = categoryTitleController.text.trim();
                          String description = categoryCodeController.text.trim();

                          if(title.isEmpty || description.isEmpty){
                            Utility.displaySuccessErrorSnackBar(context: context, title: missingInputFieldTitle, successMessage: missingInputFieldDescription, isError: true);
                            return;
                          }

                          if(file == null && !widget.comingForUpdate){
                            Utility.displaySuccessErrorSnackBar(context: context, title: "Select image for category", successMessage: "Select image for your category. Please provide complete information to proceed.", isError: true);
                            return;
                          }
                          if(widget.comingForUpdate){
                            CategoryModel category = CategoryModel(
                                imageUrl: file == null ? widget.childCategory!.imageUrl: file!.path,
                                categoryCode: description,
                                title: title,
                                createdAt:widget.childCategory!.createdAt,
                              categoryID: widget.childCategory!.categoryID
                            );
                            BlocProvider.of<CategoriesCubit>(context)
                                .updateChildCategoryCategory(
                              childCategory: category,
                              isImageUpdated: file != null,
                              parentCatDocID: widget.parentCategoryDocID
                            );
                          }else{
                          BlocProvider.of<CategoriesCubit>(context)
                              .addNewCategory(
                                  categoryCode: description,
                                  categoryTitle: title,
                                  imageFile: file!,
                            parentCategoryDocID: widget.parentCategoryDocID
                          );
                        }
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

  Widget _buildUpdateWidget() {
    return SizedBox(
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
                        child: Image.network(widget.childCategory!.imageUrl, fit: BoxFit.cover,),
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
    );
  }
}