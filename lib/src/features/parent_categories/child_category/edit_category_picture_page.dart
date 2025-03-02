import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/categories_bloc/categories_cubit.dart';
import '../../../constants/strings.dart';
import '../../../constants/styles_colors.dart';
import '../../../model/category_pictures.dart';
import '../../../utils/utility.dart';
import '../../widgets/app_textfield.dart';
import '../../widgets/cached_image.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/primary_btn.dart';
class EditCategoryPicturePage extends StatefulWidget{
  const EditCategoryPicturePage({super.key,required this.categoryPicture, required this.categoryDocID, required this.categoryTitle, required this.pictureDocID});
  final CategoryPictures categoryPicture;
  final String categoryDocID;
  final String pictureDocID;
  final String categoryTitle;

  @override
  State<EditCategoryPicturePage> createState() => _EditCategoryPicturePageState();
}

class _EditCategoryPicturePageState extends State<EditCategoryPicturePage> {
  late TextEditingController pictureCodeController;
  late Size size;

  bool isUpdating = false;
  @override
  void initState() {
    super.initState();
    pictureCodeController = TextEditingController();
    if(widget.categoryPicture.pictureCode != null){
      pictureCodeController.text = widget.categoryPicture.pictureCode!;
    }
  }


  @override
  void dispose() {
    super.dispose();
    pictureCodeController.dispose();
  }
  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Update Picture")
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: BlocConsumer<CategoriesCubit, CategoriesState>(
              builder: (ctx, state){
                if(state is UpdatingCategoryPicture){
                  return const LoadingWidget(color: Colors.black,);
                }
                return GestureDetector(
                  onTap: ()=> BlocProvider.of<CategoriesCubit>(context).editPictureOfCategory(categoryID: widget.categoryDocID, docID: widget.pictureDocID, categoryTitle: widget.categoryTitle),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),),
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: CachedImage(imageUrl: widget.categoryPicture.imageUrl, isSelected: true,)),
                  ),
                );
              },
              listener: (ctx, state){
                if(state is UpdatedCategoryPicture){
                  Navigator.of(context).pop();
                }
                else if(state is UpdatingCategoryPictureFailed){
                  Utility.displaySuccessErrorSnackBar(context: context, title: "Updating Failed", successMessage: "failed to update picture, Try again", isError: true);
                }
              },
            )),
            const SizedBox(height: 20,),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Enter picture code", style: mediumTextStyle,),
                const SizedBox(height: 5,),
                AppTextField(controller: pictureCodeController, hintText: "i.e Enter picture code",),
              ],
            ),),
            const SizedBox(height: 20,),
            Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                height: 60,
                width: double.infinity,
                child: PrimaryBtn(btnText: "Update", onTap: onUpdateCodeClick, isLoading: isUpdating, ))
            // const Spacer(),
          ],
        )
      ),
    );
  }

  void onUpdateCodeClick()async{
    debugPrint("Update tap");
    setState(() => isUpdating = true);
    String pictureCode = pictureCodeController.text.trim();
    try{
      await FirebaseFirestore.instance
          .collection(categoriesCollection)
          .doc(widget.categoryDocID)
          .collection(categoryPicturesCollection).doc(widget.pictureDocID).update({"pictureCode" : pictureCode});
      Navigator.of(context).pop();
    }catch(e){
      Utility.displaySuccessErrorSnackBar(context: context, title: "Updating Failed", successMessage: "Failed to update picture code", isError: true);
      debugPrint("Failed to update category picture code: ${e.toString()}");
    }

    setState(() => isUpdating = false);
  }
}