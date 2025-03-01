import 'package:fabric_admin/src/model/redwood_category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/sub_categories_bloc/sub_categories_cubit.dart';
import '../../../constants/strings.dart';
import '../../../model/sub_category_model.dart';
import '../../../utils/utility.dart';
import '../../widgets/app_textfield.dart';
import '../../widgets/cached_image.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/primary_btn.dart';

class CreateSubCategory extends StatefulWidget{
  final CategoryModel category;
  final String parentCatDocID;
  final bool comingForUpdate;
  final String? subCategoryTitle;
  final String? subCategoryCode;
  final String? subCategoryDocID;
  const CreateSubCategory({super.key, required this.category,required this.parentCatDocID, this.comingForUpdate = false, this.subCategoryTitle, this.subCategoryCode, this.subCategoryDocID});

  @override
  State<CreateSubCategory> createState() => _CreateSubCategoryState();
}

class _CreateSubCategoryState extends State<CreateSubCategory> {
  late TextEditingController categoryTitleController;
  late TextEditingController categoryCodeController;
  late Size size;

  @override
  void initState() {
    super.initState();
    categoryTitleController = TextEditingController();
    categoryCodeController = TextEditingController();

    if(widget.comingForUpdate){
      categoryTitleController.text = widget.subCategoryTitle!;
      categoryCodeController.text = widget.subCategoryCode!;
    }
  }


  @override
  void dispose() {
    super.dispose();
    categoryTitleController.dispose();
    categoryCodeController.dispose();
  }
  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.title),
      ),
      body: SafeArea(
        child:
        BlocConsumer<SubCategoriesCubit, SubCategoriesState>(
          builder: (BuildContext context, state) {
            if(state is CreatingSubCategory){
              return const LoadingWidget(color: Colors.black,);
            }
            return Column(
              children: [
                Expanded(child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),),
                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedImage(imageUrl: widget.category.imageUrl, isSelected: true,)),
                )),
                const SizedBox(height: 20,),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10), child: Column(
                  children: [
                    AppTextField(controller: categoryTitleController, hintText: "i.e Sub-Category Title",),
                    const SizedBox(height: 20,),
                    AppTextField(controller: categoryCodeController, hintText: "i.e Sub-Category Code",),
                  ],
                ),),
                const SizedBox(height: 20,),
                Container(
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    height: 60,
                    width: double.infinity,
                    child: PrimaryBtn(btnText: widget.comingForUpdate ?  "Update Sub-Category" : "Create Sub-Category", onTap: widget.comingForUpdate ? onUpdateBtnClick : onCreateBtnClick, isLoading: state is CreatingSubCategory || state is SubCategoryUpdating,))
                // const Spacer(),
              ],
            );
          },
          listener: (BuildContext context, state) {
            debugPrint("State is: $state");
            if(state is CreatedSubCategory){
              Navigator.of(context).pop();
            }else if(state is CreatingSubCategoryFailed){
              Utility.displaySuccessErrorSnackBar(context: context, title: "Operation failed", successMessage: state.errorMessage, isError: true);
            }else if(state is SubCategoryUpdated){
              Navigator.of(context).pop({
                "result": {
                  "title": state.updatedTitle,
                  "code": state.updatedCode,
                }
              });
            }else if(state is SubCategoryUpdatedFailed){
              debugPrint("Sub category updating failed: ${state.errorMessage}");
            }
          },
        ),
      ),
    );
  }

  void onCreateBtnClick(){
    String subCategoryTitle = categoryTitleController.text.trim();
    String subCategoryCode = categoryCodeController.text.trim();

    if(subCategoryTitle.isEmpty || subCategoryCode.isEmpty){
      Utility.displaySuccessErrorSnackBar(context: context, title: missingInputFieldTitle, successMessage: missingInputFieldDescription, isError: true);
      return;
    }
    //Call API to create sub-category
    String createdAt = DateTime.now().toString();
    SubCategoryModel subCategory = SubCategoryModel(title: subCategoryTitle, code: subCategoryCode, createdAt: createdAt);
    BlocProvider.of<SubCategoriesCubit>(context).onCreateNewSubCategory(categoryDocID: widget.parentCatDocID, subCategory: subCategory);
  }

  void onUpdateBtnClick(){
    String subCategoryTitle = categoryTitleController.text.trim();
    String subCategoryCode = categoryCodeController.text.trim();

    if(subCategoryTitle.isEmpty || subCategoryCode.isEmpty){
      Utility.displaySuccessErrorSnackBar(context: context, title: missingInputFieldTitle, successMessage: missingInputFieldDescription, isError: true);
      return;
    }

    BlocProvider.of<SubCategoriesCubit>(context).updateSubCategory(subCategoryDocID: widget.subCategoryDocID!, updatedCategoryTitle: subCategoryTitle, updatedCategoryCode: subCategoryCode,parentDocID: widget.parentCatDocID);
  }
}