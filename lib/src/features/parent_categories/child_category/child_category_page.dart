import 'package:fabric_admin/src/features/parent_categories/child_category/edit_child_category.dart';
import 'package:fabric_admin/src/model/redwood_category.dart';
import 'package:fabric_admin/src/services/categories_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../constants/app_icons_path.dart';
import '../../../constants/styles_colors.dart';
import '../../widgets/cached_image.dart';
import '../../widgets/loading_widget.dart';
import '../create_new_category.dart';

class ChildCategoryPage extends StatelessWidget{
  final CategoryModel parentCategory;
  const ChildCategoryPage({super.key, required this.parentCategory});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (ctx) => CreateNewCategoryPage(parentCategoryDocID: parentCategory.categoryID))),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99) ),
          child: const Icon(
            Icons.add,
          )
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child:  SvgPicture.asset(icHeaderWidget, width: size.width, fit: BoxFit.cover,),
                    ),
                    Image.asset(icApp, height: 75,),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 20.0),
                        child: IconButton(onPressed: ()=> Navigator.of(context).pop(), icon: const Icon(Icons.arrow_back_ios_rounded, size: 45, color: Colors.white)),
                      )
                    )
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 55.0, right: 55, top: 20, ),
                  child: Text("THE CUSTOM COLLECTION", style: headingTextStyle.copyWith(fontWeight: FontWeight.w500,  fontSize: 30),),
                ),
                // const SizedBox(height: 15,),
                Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 55.0, right: 55, top: 20, ),
                      child: StreamBuilder(
                          stream: CategoriesService.getCategoriesByDocID(parentCatDocID: parentCategory.categoryID),
                          builder: (ctx, snapshot) {
                            if(snapshot.hasData){
                              List<CategoryModel> categoriesMap = snapshot.requireData;

                              categoriesMap.sort((a, b) => a.createdAt.compareTo(b.createdAt));
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10),
                                child: GridView.builder(
                                    itemCount: categoriesMap.length,
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 4,
                                        childAspectRatio:1,
                                        mainAxisSpacing: 10,
                                        crossAxisSpacing: 25),
                                    itemBuilder: (ctx, index) {
                                      CategoryModel category = categoriesMap[index];
                                      return GestureDetector(
                                        onTap: () =>
                                            Navigator.of(context).push(
                                                MaterialPageRoute(
                                                    builder: (ctx) => EditChildCategory(category: category, parentCategoryTitle: parentCategory.title, parentCategoryDocID: parentCategory.categoryID,))),
                                        child: Padding(
                                          padding: const EdgeInsets.only(bottom: 10.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: Container(
                                                  padding: const EdgeInsets.all(2),
                                                  width: double.infinity,
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(10),
                                                    border: Border.all(color: Colors.white, width: 2),
                                                  ),
                                                  child: ClipRRect(
                                                      borderRadius: BorderRadius.circular(10),
                                                      child: CachedImage(imageUrl: category.imageUrl, boxFit: BoxFit.cover,)),
                                                ),
                                              ),
                                              const SizedBox(height: 10,),
                                              Text(category.title, style: mediumTextStyle.copyWith(fontSize: 30))
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                              );
                            }

                            return const LoadingWidget();
                          }),
                    )
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}
