/*
import 'package:fabric_admin/src/model/redwood_category.dart';
import 'package:fabric_admin/src/services/categories_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../constants/styles_colors.dart';

class ChildCategoryPage extends StatelessWidget{
  final CategoryModel parentCategory;
  const ChildCategoryPage({super.key, required this.parentCategory});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            */
/*Padding(
              padding: const EdgeInsets.only(bottom: 45.0, right: 10),
              child: Align(
                  alignment: Alignment.bottomRight,
                  child: Image.asset("assets/images/ic_bg.png", width: size.width*0.5, )),
            ),*//*

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Padding(
                  padding: const EdgeInsets.only(left: 55.0, right: 55, top: 20, ),
                  child: Text("THE CUSTOM COLLECTION", style: headingTextStyle.copyWith(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 30),),
                ),
                // const SizedBox(height: 15,),
                Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 55.0, right: 55, top: 20, ),
                      child: StreamBuilder(
                          stream: CategoriesService.getCategoriesByDocID(parentCatDocID: parentCategory.),
                          builder: (ctx, snapshot) {
                            if(snapshot.hasData){
                              List<Map<String, dynamic>> categoriesMap = snapshot.data!.docs.map((e) {
                                return {
                                  docIDKey : e.id,
                                  categoryKey : RedwoodCategory.fromMap(e.data())
                                };
                              }).toList();

                              categoriesMap.sort((a, b) => a[categoryKey].createdAt.compareTo(b[categoryKey].createdAt));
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
                                      RedwoodCategory category = categoriesMap[index][categoryKey];
                                      String docID = categoriesMap[index][docIDKey];
                                      return GestureDetector(
                                        onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (ctx)=> CategoryPicturesPage(category: category, categoryDocID: docID,))),
                                        child: Padding(
                                          padding: const EdgeInsets.only(bottom: 10.0),
                                          child: Column(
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
                                                      child: CachedImage(imageUrl: category.imageUrl,)),
                                                ),
                                              ),
                                              const SizedBox(height: 10,),
                                              Text(category.title, style: mediumTextStyle.copyWith(color: Colors.white, fontSize: 30))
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
                SizedBox(
                  width: double.infinity,
                  child:  Stack(
                    alignment: Alignment.center,
                    children: [

                      SvgPicture.asset(icFooterWidget, width: size.width, fit: BoxFit.cover,),
                      Text(appDescription,style: headingTextStyle.copyWith(color: Colors.white, fontWeight: FontWeight.w500),),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}*/
