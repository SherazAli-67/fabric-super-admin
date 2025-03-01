import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fabric_admin/src/model/redwood_category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../../bloc/sub_categories_bloc/sub_categories_cubit.dart';
import '../../../constants/strings.dart';
import '../../../constants/styles_colors.dart';
import '../../../model/sub_category_model.dart';
import '../../../utils/utility.dart';
import '../../widgets/loading_widget.dart';
import 'create_sub_category.dart';
import 'sub_categories_pictures_page.dart';

class SubCategoriesPage extends StatefulWidget{
  final String parentCategoryDocID;
  final CategoryModel parentCategory;
  
  const SubCategoriesPage({super.key, required this.parentCategoryDocID, required this.parentCategory});

  @override
  State<SubCategoriesPage> createState() => _SubCategoriesPageState();
}

class _SubCategoriesPageState extends State<SubCategoriesPage> {
  late CollectionReference subCategoriesCollectionRef;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    subCategoriesCollectionRef = FirebaseFirestore.instance.collection(categoriesCollection).doc(widget.parentCategoryDocID).collection(subCategoriesCollection);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.parentCategory.title} - Sub categories', style: headingTextStyle,),
      ),
      floatingActionButton: FloatingActionButton.extended(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(45)),
        icon: const Icon(Icons.add),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (ctx) => CreateSubCategory(
                category: widget.parentCategory,
                parentCatDocID: widget.parentCategoryDocID))), label: const Text("Create New Sub Category"),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
                child: StreamBuilder(
                    stream: subCategoriesCollectionRef.snapshots(),
                    builder: (ctx, snapshot) {
                      if(snapshot.hasData){
                        List<Map<String, dynamic>> subCategoriesMap = snapshot.data!.docs.map((e){
                          return {
                            docIDKey: e.id,
                            categoryKey: SubCategoryModel.fromMap(e.data() as Map<String, dynamic>)
                          };
                        }).toList();
                        subCategoriesMap.sort((a, b) {
                          DateTime createdAtA = DateTime.parse(a[categoryKey].createdAt);
                          DateTime createdAtB = DateTime.parse(b[categoryKey].createdAt);
                          return createdAtA.compareTo(createdAtB);
                        });
                        // List<SubCategoryModel> subCategories = snapshot.data!.docs.map((e) => SubCategoryModel.fromMap(e.data() as Map<String, dynamic>)).toList();
                        return ListView.builder(
                            itemCount: subCategoriesMap.length,
                            itemBuilder: (ctx, index){
                          SubCategoryModel subCategory = subCategoriesMap[index][categoryKey];
                          String subCategoryDocID =subCategoriesMap[index][docIDKey];
                          return Column(
                            children: [
                              Slidable(
                                  endActionPane:  ActionPane(
                                    extentRatio: 0.1,
                                    motion: const ScrollMotion(),
                                    children: [

                                      Builder(
                                        builder: (cont) {
                                          return ElevatedButton(
                                            onPressed: () async{
                                              BlocProvider.of<SubCategoriesCubit>(context).onDeleteSubCategoryClick(parentCategoryDocID: widget.parentCategoryDocID, childCategoryDocId: subCategoryDocID);
                                              Slidable.of(cont)!.close();
                                            },
                                            style: ElevatedButton.styleFrom(
                                              shape: const CircleBorder(),
                                              backgroundColor: Colors.red,
                                              padding: const EdgeInsets.all(10),
                                            ),
                                            child: const Icon(
                                              Icons.delete,
                                              color: Colors.white,
                                              size: 25,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  child:  ListTile(
                                    onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (ctx)=> SubCategoriesPicturesPage(subCategoryDocID: subCategoryDocID, subCategory: subCategory, parentCategoryDocID: widget.parentCategoryDocID, parentCategory: widget.parentCategory,))),
                                    leading: CircleAvatar(
                                      radius: 45,
                                      backgroundColor: Utility.getRandomColor(),
                                      child: Text(subCategory.code, textAlign: TextAlign.center, style: smallTextStyle.copyWith(color: Colors.white, fontSize: 12),),
                                    ),
                                    title: Text(subCategory.code, style: headingTextStyle,),
                                    subtitle: Text(subCategory.title, style: mediumTextStyle,),
                                  ),),
                              const Divider()
                            ],
                          );
                        });
                      }

                      return const LoadingWidget(color: Colors.black,);
                    }))
          ],
        ),
      ),
    );
  }
}