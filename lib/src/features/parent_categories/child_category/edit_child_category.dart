import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../bloc/categories_bloc/categories_cubit.dart';
import '../../../constants/app_icons_path.dart';
import '../../../constants/strings.dart';
import '../../../constants/styles_colors.dart';
import '../../../model/category_pictures.dart';
import '../../../model/redwood_category.dart';
import '../../../utils/utility.dart';
import '../../widgets/cached_image.dart';
import '../../widgets/loading_widget.dart';
import '../create_new_category.dart';
import 'edit_category_picture_page.dart';
import '../sub_categories/create_sub_category.dart';
import '../sub_categories/sub_categories_page.dart';

class EditChildCategory extends StatefulWidget{
  final CategoryModel category;
  final String parentCategoryDocID;
  final String parentCategoryTitle;
  const EditChildCategory({super.key, required this.parentCategoryTitle, required this.category, required this.parentCategoryDocID});

  @override
  State<EditChildCategory> createState() => _EditChildCategoryState();
}

class _EditChildCategoryState extends State<EditChildCategory> {
  late String selectedImage;
  late String categoryTitle;
  late String categoryCode;
  @override
  void initState() {
    super.initState();
    selectedImage = widget.category.imageUrl;
    categoryTitle = widget.category.title;
    categoryCode = widget.category.categoryCode;
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    //Parent CatID: 1740980464597, childID: 1740980758487
    Size size = MediaQuery.of(context).size;
    // debugPrint("Parent CatID: ${widget.parentCategoryDocID}, childID: ${widget.category.categoryID}");
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: (){},
        child: PopupMenuButton(
          elevation: 0,
          icon: const Icon(Icons.add),
          position: PopupMenuPosition.over,
          itemBuilder: (BuildContext context) {
          return [
            PopupMenuItem(child: _buildFloatingActionBtnMenuItem(icSubCategory, "View all Sub-Categories", (){
              Navigator.of(context).pop();
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (ctx) => SubCategoriesPage(
                      parentCatDocID: widget.parentCategoryDocID,
                          childCatDocID: widget.category.categoryID,
                          childCatTitle: widget.category.title,
                        )));
              })),
            PopupMenuItem(child: _buildFloatingActionBtnMenuItem(icSubCategory, "Create new Sub-Category", (){
              Navigator.of(context).pop();
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (ctx) =>
                        CreateSubCategory(
                          parentCategoryDocID: widget.parentCategoryDocID,
                          childCategoryDocID: widget.category.categoryID,
                        )));
              })),
            PopupMenuItem(child:  _buildFloatingActionBtnMenuItem(icGallery, "Upload Pictures", (){
              Navigator.of(context).pop();
              BlocProvider.of<CategoriesCubit>(context)
                  .uploadingCategoryPictures(
                parentCatDocID: widget.parentCategoryDocID,
                  categoryDocID: widget.category.categoryID,
                  categoryTitle: widget.category.title);
            })),
          ];
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if(Platform.isIOS)
                    IconButton(onPressed: ()=> Navigator.of(context).pop(), icon: const Icon(Icons.arrow_back_ios_rounded)),
                  Text(categoryTitle, style: headingTextStyle.copyWith(fontSize: 30),),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15.0),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          BlocConsumer<CategoriesCubit, CategoriesState>(
                            builder: (BuildContext context, CategoriesState state) {
                              return GestureDetector(
                                  onTap: () =>
                                      BlocProvider.of<CategoriesCubit>(context)
                                          .deleteChildCategory(
                                              parentCatID: widget.parentCategoryDocID,
                                              categoryTitle: widget.category.title,
                                              categoryID: widget.category.categoryID),

                                  child: SvgPicture.asset(icDelete, colorFilter: const ColorFilter.mode(Colors.red, BlendMode.srcIn),));
                            },
                            listener: (BuildContext context, CategoriesState state) {
                              if(state is CategoryDeleted){
                                Navigator.of(context).pop();
                              }
                            },

                          ),
                          const VerticalDivider(),
                          GestureDetector(
                              onTap: () async{
                                CategoryModel category = CategoryModel(
                                    imageUrl: selectedImage,
                                    categoryCode: categoryCode,
                                    title: categoryTitle,
                                    createdAt: widget.category.createdAt,
                                  categoryID: widget.category.categoryID
                                );
                                var result = await Navigator.of(context)
                                    .push(MaterialPageRoute(
                                        builder: (ctx) => CreateNewCategoryPage(
                                              comingForUpdate: true,
                                              parentCategoryDocID: widget.parentCategoryDocID,
                                              childCategory: category,
                                            )));
                                if(result != null){
                                  selectedImage = result['result']['imageUrl'];
                                  categoryTitle = result['result']['title'];
                                  categoryCode = result['result']['code'];
                                  setState(() {});
                                }
                              },
                              child: SvgPicture.asset(icEdit, colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn))),
                        ],
                      ),
                    ),
                  )
                ],
              ),
              Expanded(
                child: BlocConsumer<CategoriesCubit, CategoriesState>(
                  builder: (BuildContext context, state) {
                    if(state is UploadingCategoryPictures){
                      return const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          LoadingWidget(color: Colors.black,),
                          SizedBox(height: 10,),
                          Text("Pictures are uploading, This may take a while...")
                        ],
                      );
                    }else if(state is DeletingCategory){
                      return  Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const LoadingWidget(color: Colors.black,),
                          const SizedBox(height: 10,),
                          Text("${widget.category.title} is being deleted, This may take a while ...")
                        ],
                      );
                    }
                    return Column(
                      children: [
                        const SizedBox(height: 10),


                        Expanded(
                          child: Container(
                            // width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            clipBehavior: Clip.hardEdge, // Ensure content is clipped
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10), // Apply border radius
                              child: CachedNetworkImage(
                                imageUrl: selectedImage,
                                fit: BoxFit.cover, // Ensures image fits well within the border
                                progressIndicatorBuilder: (context, url, downloadProgress) => Platform.isIOS ?const  LoadingWidget(color: Colors.black,) :  Center(child: CircularProgressIndicator(value: downloadProgress.progress, color: Colors.black,)),
                                errorWidget: (context, url, error) => const Icon(Icons.error),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),
                      ],
                    );
                  },
                  listener: (BuildContext context, Object? state) {},
                ),
              ),
              StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection(categoriesCollection)
                      .doc(widget.parentCategoryDocID)
                      .collection(categoriesCollection)
                      .doc(widget.category.categoryID)
                      .collection(categoryPicturesCollection)
                      .snapshots(),
                  builder: (ctx, snapshot) {
                    if(snapshot.hasData){
                      List<Map<String, dynamic>> picturesMap = snapshot.data!.docs.map((e){
                        return {
                          categoryKey : CategoryPictures.fromMap(e.data()),
                          docIDKey : e.id
                        };
                      }).toList();
                      picturesMap.sort((a, b) {
                        DateTime createdAtA = DateTime.parse(a[categoryKey].createdAt);
                        DateTime createdAtB = DateTime.parse(b[categoryKey].createdAt);
                        return createdAtA.compareTo(createdAtB);
                      });
                     checkForFirstAndLastPictureDisability(picturesMap);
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
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Column(
                                  children: [
                                    GestureDetector(
                                      onTap: (){
                                        selectedImage = picture.imageUrl;
                                        setState((){});},
                                      child: Container(
                                          height: size.height * 0.2,
                                          width: size.width * 0.2,
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: selectedImage == picture.imageUrl
                                                  ? Border.all(
                                                      color: Colors.green,
                                                      width: 2)
                                                  : const Border()),
                                          child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: CachedImage(
                                                imageUrl:picture.imageUrl,
                                                boxFit: BoxFit.cover           ,
                                              ))),
                                    ),
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    IntrinsicHeight(
                                      child: Row(
                                        children: [
                                          GestureDetector(
                                            onTap: () => BlocProvider.of<
                                                    CategoriesCubit>(context)
                                                .deleteChildCategoryPicture(
                                                    parentCatDocID: widget.parentCategoryDocID,
                                                    childCatDocID: widget.category.categoryID,
                                                    pictureDocID: docID),
                                            child: SvgPicture.asset(
                                              icDelete,
                                                colorFilter: const ColorFilter.mode(Colors.red, BlendMode.srcIn)
                                            ),
                                          ),
                                          const VerticalDivider(),
                                          GestureDetector(
                                            onTap: (){
                                              Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                      builder: (ctx) =>
                                                          EditCategoryPicturePage(
                                                            parentCatDocID: widget.parentCategoryDocID,
                                                            categoryPicture: picture,
                                                            categoryDocID: widget.category.categoryID,
                                                            pictureDocID: docID,
                                                            categoryTitle: widget.category.title,
                                                          )));
                                            },
                                            child: SvgPicture.asset(
                                              icEdit,
                                              colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                            ),
                                          ),
                                          const VerticalDivider(),
                                          GestureDetector(
                                            onTap: (){
                                              if(index == 0 || index == picturesMap.length-1){
                                                Utility.displaySuccessErrorSnackBar(context: context, title: "Action Not Allowed", successMessage: "The first and last picture of categories cannot be set to disabled", isError: true);
                                              }else{
                                                BlocProvider.of<CategoriesCubit>(context)
                                                    .disablePicture(
                                                        parentCatDocID: widget.parentCategoryDocID,
                                                        childCategoryDocID: widget.category.categoryID,
                                                        pictureDocID: docID,
                                                        setDisable: !picture.isDisabled,
                                                        context: context);
                                              }
                                            },
                                            child: SvgPicture.asset(
                                              icDisable,
                                              colorFilter: ColorFilter.mode( picture.isDisabled ? Colors.green : Colors.grey, BlendMode.srcIn)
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


                    return const LoadingWidget();
                  })
              // Expanded(child: Image.)
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionBtnMenuItem(String icon, String description, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                // color: Colors.blueGrey,
                borderRadius: BorderRadius.circular(45),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(icon),
                  const SizedBox(width: 10,),
                  Text(description, style: smallTextStyle,)
                ],
              ),
            ),
    );
  }

  void checkForFirstAndLastPictureDisability(List<Map<String, dynamic>> picturesMap ) {
    if(picturesMap.isEmpty){
      return;
    }
    CategoryPictures firstItem = picturesMap[0][categoryKey];
    CategoryPictures lastItem = picturesMap[picturesMap.length-1][categoryKey];

    if(firstItem.isDisabled){
      BlocProvider.of<CategoriesCubit>(context).disablePicture(
        parentCatDocID: widget.parentCategoryDocID,
          childCategoryDocID: widget.category.categoryID,
          pictureDocID: picturesMap[0][docIDKey],
          setDisable: false,
          context: context,
          showSnackBar: false);
    }
    if(lastItem.isDisabled){
      BlocProvider.of<CategoriesCubit>(context).disablePicture(
        parentCatDocID: widget.parentCategoryDocID,
          childCategoryDocID: widget.category.categoryID,
          pictureDocID: picturesMap[picturesMap.length - 1][docIDKey],
          setDisable: false,
          context: context,
          showSnackBar: false);
    }
  }
}