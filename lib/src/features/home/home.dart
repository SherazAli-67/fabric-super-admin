import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:badges/badges.dart' as badges;
import 'package:super_admin/src/features/admin_request_page.dart';
import '../../constants/app_icons_path.dart';
import '../../constants/styles_colors.dart';
import '../../model/redwood_category.dart';
import '../../model/user_request.dart';
import '../../services/categories_service.dart';
import '../../services/user_service.dart';
import '../parent_categories/child_category/child_category_page.dart';
import '../parent_categories/create_new_parent_category.dart';
import '../profile_page.dart';
import '../users_request_page.dart';
import '../widgets/cached_image.dart';
import '../widgets/loading_widget.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String _deletingCategoryID = '';
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery
        .of(context)
        .size;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (ctx) => const CreateNewParentCategoryPage())),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
          child: const Icon(
            Icons.add,
          )
      ),
      body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                StreamBuilder(
                    stream: UserService.getAdminUser, builder: (ctx, snapshot) {
                  if (snapshot.hasData) {
                    UserRequest admin = snapshot.requireData;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Welcome ${admin.requestedByUserName}",
                              style: headingTextStyle,),
                            IconButton(onPressed: () =>
                                Navigator.of(context).push(MaterialPageRoute(
                                    builder: (ctx) => const ProfilePage())),
                                icon: SvgPicture.asset(icUser, ))
                          ],
                        ),
                        const SizedBox(height: 20,),

                      ],
                    );
                  }

                  return const SizedBox();
                }),
                const SizedBox(height: 20,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Fabric Studio Categories",
                      style: mediumTextStyle.copyWith(fontSize: 24, fontWeight: FontWeight.w500),),

                   PopupMenuButton(
                     elevation: 1,
                     color: Colors.white,
                     position: PopupMenuPosition.under,
                     icon: const Icon(Icons.more_vert_rounded),
                       onSelected: (val){
                         if(val == 1){
                           Navigator.of(context).push(
                               MaterialPageRoute(
                                   builder: (ctx) =>
                                   const UsersRequestPage()));
                         }else{
                           Navigator.of(context).push(
                               MaterialPageRoute(
                                   builder: (ctx) =>
                                   const AdminRequestsPage()));
                         }
                       },
                       itemBuilder: (ctx){
                     return [
                       PopupMenuItem(
                           value: 1,
                           child: Row(
                             spacing: 20,
                         children: [
                           const Text("Users requests", style: mediumTextStyle,),
                           StreamBuilder(stream: UserService.getUserRequestsList, builder: (ctx, snapshot){

                             if(snapshot.hasData && snapshot.requireData.isNotEmpty){
                               return Text('${snapshot.requireData.length}', style: mediumTextStyle,);
                             }

                             return const SizedBox();
                           })
                         ],
                       )),

                       PopupMenuItem(
                           value: 2,
                           child: Row(
                             spacing: 20,
                         children: [
                           const Text("Admin requests", style: mediumTextStyle,),
                           StreamBuilder(stream: UserService.getUserRequestsList, builder: (ctx, snapshot){

                             if(snapshot.hasData && snapshot.requireData.isNotEmpty){
                               return Text('${snapshot.requireData.length}', style: mediumTextStyle,);
                             }

                             return const SizedBox();
                           })
                         ],
                       ))
                     ];
                   })
                   /* StreamBuilder(
                      stream: UserService.getUserRequestsList,
                      builder: (ctx, snapshot) {
                        if (snapshot.hasData) {
                          return GestureDetector(
                            onTap: () =>
                                Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (ctx) =>
                                        const UsersRequestPage())),
                            child: badges.Badge(
                                position:
                                badges.BadgePosition.topEnd(top: -15, end: -12),
                                showBadge: true,
                                ignorePointer: false,
                                onTap: () {},
                                badgeContent: Text(
                                  snapshot.data!.length.toString(),
                                  style: smallTextStyle.copyWith(
                                      fontSize: 12, color: Colors.white),
                                ),
                                badgeAnimation: const badges.BadgeAnimation
                                    .rotation(
                                  animationDuration: Duration(seconds: 1),
                                  colorChangeAnimationDuration: Duration(
                                      seconds: 1),
                                  loopAnimation: false,
                                  curve: Curves.fastOutSlowIn,
                                  colorChangeAnimationCurve: Curves.easeInCubic,
                                ),
                                badgeStyle: badges.BadgeStyle(
                                  shape: badges.BadgeShape.circle,
                                  badgeColor: primaryColor,
                                  padding: const EdgeInsets.all(10),
                                  borderRadius: BorderRadius.circular(4),
                                  borderSide:
                                  const BorderSide(
                                      color: Colors.white, width: 2),
                                  elevation: 0,
                                ),
                                child: SvgPicture.asset(userRequests, height: 35,)),
                          );
                        }
                        return Text(
                          "0",
                          style: smallTextStyle.copyWith(
                              fontSize: 12, color: Colors.white),
                        );
                      },
                    ),*/
                    // SvgPicture.asset(userRequests)
                  ],
                ),
                const SizedBox(height: 8,),
                StreamBuilder(stream: CategoriesService.getParentCategories(),
                    builder: (ctx, snapshot) {
                      if (snapshot.hasData && snapshot.data != null) {
                        List<CategoryModel> categories = snapshot.requireData;
                        categories.sort((a, b) => a.createdAt.compareTo(b.createdAt));
                        return categories.isNotEmpty 
                            ? SizedBox(
                          height: size.height * 0.6,
                          child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length,
                              itemBuilder: (ctx, index) {
                                CategoryModel category = categories[index];
                                return GestureDetector(
                                  onTap: () =>
                                      Navigator.of(context).push(
                                          MaterialPageRoute(builder: (ctx) => ChildCategoryPage(parentCategory: category))),
                                  child: Stack(
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.only(
                                            top: 10, bottom: 10, right: 15),
                                        height: size.height * .6,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: borderColor),
                                          borderRadius: BorderRadius.circular(
                                              10),
                                        ),
                                        child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                                10),
                                            child: CachedImage(
                                              imageUrl: category.imageUrl,)),
                                      ),
                                      Positioned(
                                        bottom: 20,
                                        left: 20,
                                        child: Text(category.title,
                                          style: headingTextStyle.copyWith(
                                              fontSize: 45,
                                              color: Colors.white),),),
                                      Positioned(
                                      top: 20,
                                      right: 20,
                                      child: PopupMenuButton(
                                          elevation: 0,
                                          icon: const Icon(
                                            Icons.more_vert,
                                            color: Colors.white,
                                          ),
                                          position: PopupMenuPosition.over,
                                          itemBuilder: (ctx,) {
                                            return [
                                              PopupMenuItem(
                                                  child: _buildFloatingActionBtnMenuItem(
                                                      icEdit,
                                                      "Edit Category",
                                                      () => _onEditCategoryTap(
                                                          context,
                                                          category: category))),
                                              PopupMenuItem(
                                                  child: _buildFloatingActionBtnMenuItem(
                                                      icDelete,
                                                      "Delete Category",
                                                      () => _onDeleteCategoryTap(context, category: category))),
                                            ];
                                          })),
                                      if(_deletingCategoryID == category.categoryID)
                                      Container(
                                        margin: const EdgeInsets.only(top: 10, bottom: 10, right: 15),
                                        height: size.height * .6,
                                        width: size.width*0.6,

                                        child: const Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            LoadingWidget(color: Colors.black),
                                            SizedBox(height: 10,),
                                            Text("Deleting Category...", style: mediumTextStyle,)
                                          ],
                                        )
                                      ),
                                ],
                                  ),
                                );
                              }),
                        ) 
                            : const Expanded(child: Center(child: Text("No Categories Available", style: headingTextStyle,),))
                        ;
                      }
                      return const Padding(
                        padding: EdgeInsets.all(45.0),
                        child: LoadingWidget(color: Colors.black,),
                      );
                    })
              ],
            ),
          )
      ),
    );
  }

  void printListOfSevenDays() {
    for (int i = -7; i <= 1; i++) {
      debugPrint(DateTime.now().add(Duration(days: i)).toString());
    }
  }

  Widget _buildFloatingActionBtnMenuItem(String icon, String description,
      VoidCallback onTap) {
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

 void _onEditCategoryTap(BuildContext context, {required CategoryModel category}) {
    Navigator.of(context).pop();
    Navigator.of(context).push(MaterialPageRoute(builder: (ctx)=> CreateNewParentCategoryPage(category: category, comingForUpdate: true,)));
  }

 void _onDeleteCategoryTap(BuildContext context, {required CategoryModel category}) async{
    Navigator.of(context).pop();
    setState(()=> _deletingCategoryID = category.categoryID);
    try{
     await CategoriesService.deleteParentCategory(categoryDocID: category.categoryID);
    }catch(e){
      debugPrint("Deleting category failed: ${e.toString()}");
    }

  }
}