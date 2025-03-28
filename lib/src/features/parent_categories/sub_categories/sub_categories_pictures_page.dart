import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../bloc/sub_categories_bloc/sub_categories_cubit.dart';
import '../../../constants/app_icons_path.dart';
import '../../../constants/strings.dart';
import '../../../constants/styles_colors.dart';
import '../../../model/category_pictures.dart';
import '../../../model/sub_category_model.dart';
import '../../../utils/utility.dart';
import '../../widgets/cached_image.dart';
import '../../widgets/loading_widget.dart';
import 'create_sub_category.dart';
import 'edit_subcategory_picture_page.dart';

class SubCategoriesPicturesPage extends StatefulWidget{
  const SubCategoriesPicturesPage({super.key, required this.parentCategoryDocID, required this.subCategory, required this.childCategoryDocID});
  final SubCategoryModel subCategory;
  final String childCategoryDocID;
  final String parentCategoryDocID;
  @override
  State<SubCategoriesPicturesPage> createState() => _SubCategoriesPicturesPageState();
}

class _SubCategoriesPicturesPageState extends State<SubCategoriesPicturesPage> {

  late String categoryTitle;
  late String categoryCode;
  @override
  void initState() {
    super.initState();
    categoryTitle = widget.subCategory.title;
    categoryCode = widget.subCategory.code;
  }
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: Text(categoryTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  BlocConsumer<SubCategoriesCubit, SubCategoriesState>(
                    builder: (BuildContext context, SubCategoriesState state) {
                      return GestureDetector(
                          onTap: () =>
                              BlocProvider.of<SubCategoriesCubit>(context)
                                  .deleteCategory(
                                  parentCategoryDocID: widget.parentCategoryDocID,
                                  childCategoryDocID: widget.childCategoryDocID,
                                  subCategoryID: widget.subCategory.docID),
                          child: SvgPicture.asset(icDelete, colorFilter: const ColorFilter.mode(Colors.red, BlendMode.srcIn),));
                    },
                    listener: (BuildContext context, SubCategoriesState state) {
                      if(state is SubCategoryDeleted){
                        Navigator.of(context).pop();
                      }
                    },

                  ),
                  const VerticalDivider(),
                  GestureDetector(
                      onTap: () async{
                        var result =
                            await Navigator.of(context).push(MaterialPageRoute(
                                builder: (ctx) => CreateSubCategory(
                                      parentCategoryDocID: widget.parentCategoryDocID,
                                      comingForUpdate: true,
                                      subCategoryTitle: categoryTitle,
                                      subCategoryCode: categoryCode,
                                      subCategoryDocID: widget.subCategory.docID, childCategoryDocID:widget.childCategoryDocID,
                                    )));
                        if(result != null){
                          categoryTitle = result['result']['title'];
                          categoryCode = result['result']['code'];
                          setState(() {});
                        }

                      },
                      child: SvgPicture.asset(icEdit,)),
                ],
              ),
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: () => BlocProvider.of<SubCategoriesCubit>(context)
                  .uploadingCategoryPictures(
            parentCategoryDocID: widget.parentCategoryDocID,
                childCategoryDocID: widget.childCategoryDocID,
                subCategoryDocID: widget.subCategory.docID,
              ),
          child: const Icon(Icons.add)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: BlocConsumer<SubCategoriesCubit, SubCategoriesState>(
                  builder: (BuildContext context, state) {
                    if(state is SelectedImage){
                      return Column(
                        children: [
                          Expanded(child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),),
                            child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CachedImage(imageUrl: state.imageUrl, isSelected: true, boxFit: BoxFit.cover,)),
                          )),
                          const SizedBox(height: 20,),
                          // const Spacer(),
                        ],
                      );
                    }

                    return Container(
                      alignment: Alignment.center,
                      width: double.infinity,
                      height: size.height*0.4,
                      margin: const EdgeInsets.all(15),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.green)
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(icGallery, height: 75,  colorFilter: const ColorFilter.mode(Colors.green, BlendMode.srcIn)),
                          const SizedBox(height: 10,),
                          const Text("Select a picture to display", style: mediumTextStyle,),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: Colors.grey,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Text("Pick an Image", style: mediumTextStyle.copyWith(color: Colors.white),),
                              ),
                            ],
                          )
                        ],
                      ),
                    );
                  },
                  listener: (BuildContext context,  state) {  },
              ),
            ),
            BlocConsumer<SubCategoriesCubit, SubCategoriesState>(
              builder: (BuildContext context, SubCategoriesState state) {
                if(state is UploadingSubCategoryPictures){
                  return const Column(
                    children: [
                      Text("Uploading new pictures to category, This may take a while", style: mediumTextStyle,),
                      SizedBox(height: 10,),
                      LoadingWidget(color: Colors.black,),
                    ],
                  );
                }
                return StreamBuilder(
                    stream: FirebaseFirestore.instance
                        .collection(categoriesCollection)
                        .doc(widget.parentCategoryDocID)
                        .collection(categoriesCollection)
                        .doc(widget.childCategoryDocID)
                        .collection(subCategoriesCollection)
                        .doc(widget.subCategory.docID)
                        .collection(categoryPicturesCollection)
                        .snapshots(),
                    builder: (ctx, snapshot){
                      if(snapshot.hasData){
                        List<Map<String, dynamic>> picturesMap = snapshot.data!.docs.map((e){
                          return {
                            categoryKey :  CategoryPictures.fromMap(e.data()),
                            docIDKey : e.id
                          };
                        }).toList();

                        picturesMap.sort((a, b) {
                          DateTime createdAtA = DateTime.parse(a[categoryKey].createdAt);
                          DateTime createdAtB = DateTime.parse(b[categoryKey].createdAt);
                          return createdAtA.compareTo(createdAtB);
                        });
                        checkForFirstAndLastPictureDisability(picturesMap, context);
                        return SizedBox(
                          height: size.height*0.3,
                          width: size.width,
                          child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: picturesMap.length,
                              itemBuilder: (ctx, index) {
                                CategoryPictures picture = picturesMap[index][categoryKey];
                                String docID = picturesMap[index][docIDKey];
                                return Padding(
                                  padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                                  child: Column(
                                    children: [
                                      GestureDetector(
                                        onTap: ()=> BlocProvider.of<SubCategoriesCubit>(context).updateSelectedImage(imageUrl: picture.imageUrl),
                                        child: Container(
                                            height: size.height * 0.2,
                                            width: size.width * 0.2,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                              BorderRadius.circular(10),),
                                            child: ClipRRect(
                                                borderRadius:
                                                BorderRadius.circular(10),
                                                child: CachedImage(
                                                  imageUrl:picture.imageUrl,
                                                  boxFit: BoxFit.cover,
                                                ))),
                                      ),
                                      const SizedBox(
                                        height: 5,
                                      ),
                                      IntrinsicHeight(
                                        child: Row(
                                          children: [
                                            GestureDetector(
                                              onTap: () => BlocProvider.of<SubCategoriesCubit>(context)
                                                  .deleteCategoryPicture(
                                                parentCategoryDocID: widget.parentCategoryDocID,
                                                      childCategoryDocID: widget.childCategoryDocID,
                                                      subCategoryDocID: widget.subCategory.docID,
                                                      pictureDocID: docID),
                                              child: SvgPicture.asset(
                                                icDelete,
                                                colorFilter: const ColorFilter.mode(Colors.red, BlendMode.srcIn),
                                              ),
                                            ),
                                            const VerticalDivider(),
                                            GestureDetector(
                                              onTap: (){
                                                Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                        builder: (ctx) => EditSubCatPicture(
                                                          parentCatDocID: widget.parentCategoryDocID,
                                                            categoryPicture: picture,
                                                            childCategoryDocID: widget.childCategoryDocID,
                                                            subCatDocID: widget.subCategory.docID,
                                                            pictureDocID: docID)));
                                              },
                                              child: SvgPicture.asset(
                                                icEdit, colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                              ),
                                            ),
                                            const VerticalDivider(),
                                            GestureDetector(
                                              onTap: (){
                                                if(index == 0 || index == picturesMap.length-1){
                                                  Utility.displaySuccessErrorSnackBar(context: context, title: "Action Not Allowed", successMessage: "The first and last picture of categories cannot be set to disabled", isError: true);
                                                }else{
                                                  BlocProvider.of<SubCategoriesCubit>(context)
                                                      .disablePicture(
                                                    parentCategoryDocID: widget.parentCategoryDocID,
                                                          childCategoryDocID: widget.childCategoryDocID,
                                                          subCategoryDocID: widget.subCategory.docID,
                                                          pictureDocID: docID,
                                                          setDisable: !picture.isDisabled,
                                                          context: context);
                                                }
                                              },

                                              child: SvgPicture.asset(
                                                icDisable,
                                                colorFilter: ColorFilter.mode(picture.isDisabled ? Colors.green : Colors.grey, BlendMode.srcIn),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                        );
                      }

                      return const LoadingWidget(color: Colors.black,);
                    });
              },
              listener: (BuildContext context, SubCategoriesState state) {  },
            )
          ],
        ),
      ),
    );
  }

  void checkForFirstAndLastPictureDisability(List<Map<String, dynamic>> picturesMap, BuildContext context ) {
    if(picturesMap.isEmpty){
      return;
    }
    CategoryPictures firstItem = picturesMap[0][categoryKey];
    CategoryPictures lastItem = picturesMap[picturesMap.length-1][categoryKey];

    if(firstItem.isDisabled){
      BlocProvider.of<SubCategoriesCubit>(context).disablePicture(
        parentCategoryDocID: widget.parentCategoryDocID,
          childCategoryDocID: widget.childCategoryDocID,
          subCategoryDocID: widget.subCategory.docID,
          pictureDocID: picturesMap[0][docIDKey],
          setDisable: false,
          context: context,
          showSnackBar: false);
    }
    if(lastItem.isDisabled){
      BlocProvider.of<SubCategoriesCubit>(context).disablePicture(
        parentCategoryDocID: widget.parentCategoryDocID,
          childCategoryDocID: widget.childCategoryDocID,
          subCategoryDocID: widget.subCategory.docID,
          pictureDocID: picturesMap[picturesMap.length - 1][docIDKey],
          setDisable: false,
          context: context,
          showSnackBar: false);
    }
  }
}