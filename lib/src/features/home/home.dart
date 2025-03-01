import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fabric_admin/src/features/users_request_page.dart';
import 'package:fabric_admin/src/model/redwood_category.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:badges/badges.dart' as badges;

import '../../constants/app_icons_path.dart';
import '../../constants/strings.dart';
import '../../constants/styles_colors.dart';
import '../../model/user_request.dart';
import '../parent_categories/create_new_category.dart';
import '../parent_categories/edit_category.dart';
import '../profile_page.dart';
import '../widgets/cached_image.dart';
import '../widgets/loading_widget.dart';

class Home extends StatefulWidget{
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String adminName = '';
  late DocumentReference userDocRef;
  late CollectionReference userRequestsRef;
  late CollectionReference categoriesRef;
  

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    userDocRef = FirebaseFirestore.instance.collection(adminCollection).doc(FirebaseAuth.instance.currentUser!.uid);
    userRequestsRef = FirebaseFirestore.instance.collection(codeRequestCollection);
    categoriesRef = FirebaseFirestore.instance.collection(categoriesCollection);
  }
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (ctx)=> const CreateNewCategoryPage())),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99) ),
        child: const Icon(
          Icons.add,
        )
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              StreamBuilder(stream: userDocRef.snapshots(), builder: (ctx, snapshot){
                if(snapshot.hasData){
                  UserRequest admin = UserRequest.fromMap( snapshot.data!.data() as Map<String, dynamic>);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Welcome ${admin.requestedByUserName}", style: headingTextStyle,),
                      IconButton(onPressed: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (ctx)=> const ProfilePage())), icon: SvgPicture.asset(icUser))
                    ],
                  );
                }

                return const SizedBox();
              }),
              const SizedBox(height: 20,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Redwood Categories", style: mediumTextStyle.copyWith(fontSize: 24),),
                  StreamBuilder(
                  stream: userRequestsRef
                      .where("isApproved", isEqualTo: false)
                      .snapshots(),
                  builder: (ctx, snapshot) {
                    if (snapshot.hasData) {
                      return GestureDetector(
                        onTap: ()=> Navigator.of(context).push(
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
                              snapshot.data!.size.toString(),
                              style: smallTextStyle.copyWith(
                                  fontSize: 12, color: Colors.white),
                            ),
                            badgeAnimation: const badges.BadgeAnimation.rotation(
                              animationDuration: Duration(seconds: 1),
                              colorChangeAnimationDuration: Duration(seconds: 1),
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
                                  const BorderSide(color: Colors.white, width: 2),
                              elevation: 0,
                            ),
                            child: SvgPicture.asset(userRequests)),
                      );
                    }
                    return Text(
                      "0",
                      style: smallTextStyle.copyWith(
                          fontSize: 12, color: Colors.white),
                    );
                  },
                ),

                // SvgPicture.asset(userRequests)
                ],
              ),
              StreamBuilder(stream: categoriesRef.snapshots(), builder: (ctx, snapshot){
                if(snapshot.hasData && snapshot.data != null){

                  List<Map<String, dynamic>> categories  =snapshot.data!.docs.map((e){
                    String docID = e.id;
                    CategoryModel category = CategoryModel.fromMap(e.data() as Map<String, dynamic>);
                    return {
                      docIDKey : docID,
                      categoryKey : category
                    };
                  }).toList();
                  categories.sort((a, b) => a[categoryKey].createdAt.compareTo(b[categoryKey].createdAt));


                  return SizedBox(
                    height: size.height*0.6,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        itemBuilder: (ctx, index){
                        CategoryModel category = categories[index][categoryKey];
                        String docID = categories[index][docIDKey];
                          return GestureDetector(
                            onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (ctx)=> EditCategory(category: category, categoryDocID: docID,))),
                            child: Stack(
                              children: [
                                Container(
                                  // width: size.width*0.5,

                                  margin: const EdgeInsets.only(top: 10, bottom: 10, right: 15),
                                  height: size.height*.6,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: borderColor),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: CachedImage(imageUrl: category.imageUrl,)),
                                ),
                                Positioned(
                                  bottom: 20,
                                  left: 20,
                                  child: Text(category.title, style: headingTextStyle.copyWith(fontSize: 45, color: Colors.white),),)
                              ],
                            ),
                          );
                    }),
                  );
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

  void printListOfSevenDays(){
    for(int i = -7;i<=1;i++){
      debugPrint(DateTime.now().add(Duration(days: i)).toString());
    }
  }
}