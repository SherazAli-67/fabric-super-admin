import 'package:fabric_admin/src/features/parent_categories/child_category/edit_child_category.dart';
import 'package:fabric_admin/src/model/redwood_category.dart';
import 'package:fabric_admin/src/services/categories_service.dart';
import 'package:flutter/material.dart';
import '../../../constants/styles_colors.dart';
import '../../widgets/cached_image.dart';
import '../../widgets/loading_widget.dart';
import '../create_new_category.dart';

class ChildCategoryPage extends StatelessWidget{
  final CategoryModel parentCategory;
  const ChildCategoryPage({super.key, required this.parentCategory});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text('${parentCategory.title}\'s Collection', style: headingTextStyle,),
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (ctx) => CreateNewCategoryPage(parentCategoryDocID: parentCategory.categoryID))),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99) ),
          child: const Icon(Icons.add,)
      ),
      body: SafeArea(
        child:Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("THE CUSTOM COLLECTION", style: headingTextStyle.copyWith(fontWeight: FontWeight.w500,  fontSize: 30),),
              const SizedBox(height: 15,),
              Expanded(
                  child: StreamBuilder(
                      stream: CategoriesService.getCategoriesByDocID(parentCatDocID: parentCategory.categoryID),
                      builder: (ctx, snapshot) {
                        if(snapshot.hasData){
                          List<CategoryModel> categoriesMap = snapshot.requireData;

                          categoriesMap.sort((a, b) => a.createdAt.compareTo(b.createdAt));
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: GridView.builder(
                                itemCount: categoriesMap.length,
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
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
                                      padding: const EdgeInsets.only(bottom: 15.0),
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
                      })
              ),
            ],
          ),
        ),
      ),
    );
  }

}
