
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/styles_colors.dart';
import '../model/user_request.dart';
import 'authentication/login_page.dart';
import 'widgets/ios_back_btn.dart';
import 'widgets/loading_widget.dart';
import 'widgets/primary_btn.dart';

class ProfilePage extends StatefulWidget{
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isImagePicked = false;
  late File file;
  bool imageUploading = false;
  late BuildContext dialogContext;
  late Size size;
  bool deleteLoading = false;
  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;
   return Scaffold(
     body: SafeArea(
       child: StreamBuilder(
         stream: FirebaseFirestore.instance.collection("admin").doc(FirebaseAuth.instance.currentUser!.uid).snapshots(),
         builder: (ctx, snapshot){
           if(snapshot.hasData){
            UserRequest admin = UserRequest.fromMap(snapshot.data!.data()!);

             return Padding(
               padding: const EdgeInsets.all(8.0),
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   if(Platform.isIOS)
                     const IOSBackBtn(),
                   Container(
                     padding: const EdgeInsets.all(15),
                     margin: EdgeInsets.symmetric(horizontal: size.width*0.2, vertical: 10),
                     decoration: BoxDecoration(
                         color: Colors.white,
                         border: Border.all(color: Colors.grey),
                         borderRadius: BorderRadius.circular(10)
                     ),
                     child: Column(
                       children: [
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             const Text("Full Name"),
                             Text(admin.requestedByUserName, style: mediumTextStyle,),
                           ],
                         ),

                       ],
                     ),
                   ),
                   SizedBox(height: size.height*0.1,),
                   Align(
                     alignment: Alignment.center,
                     child: SizedBox(
                       height: 60,
                       width: size.width*0.4,
                       child: PrimaryBtn(btnText: "Logout", onTap: ()async{
                         await FirebaseAuth.instance.signOut();
                         _navigateToLogin();
                       }),
                     ),
                   ),

                   Center(
                     child: Container(
                       padding: const EdgeInsets.all(10),
                       height: 65,
                       margin: EdgeInsets.only(top: size.height*0.1),
                       width: size.width*0.4,
                       decoration: BoxDecoration(
                         borderRadius: BorderRadius.circular(10),
                         color: Colors.red,
                       ),
                       alignment: Alignment.center,
                       child: InkWell(

                           onTap: onDeleteAccountTap,
                           child: Text("Delete Account", style: headingTextStyle.copyWith(color: Colors.white),)),
                     ),
                   )
                 ],
               ),
             );
           }
           return const LoadingWidget();
         },
       )
     ),
   );
  }

  void onPickImage()async{
    ImagePicker imagePicker = ImagePicker();
    XFile? imagePicked = await imagePicker.pickImage(source: ImageSource.gallery);
    if(imagePicked != null){
      isImagePicked = true;
      imageUploading = true;
      setState(() {});
      file = File(imagePicked.path);
      final storageRef = FirebaseStorage.instance.ref().child('images/${DateTime.now().millisecondsSinceEpoch}.jpg');

      // Upload the image to Firebase Storage
      await storageRef.putFile(file);
      final downloadUrl = await storageRef.getDownloadURL();
      debugPrint("Download url: $downloadUrl");
      String userID = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection("admin").doc(userID).update({"profile" : downloadUrl});
      imageUploading = false;
      setState(() {});
    }
  }

  void onDeleteAccountTap(){

    showDialog(context: context, builder: (ctx){
      dialogContext = ctx;
      return StatefulBuilder(builder: (thisLowerContext, innerSetState) {

        return AlertDialog(
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.delete),
              const SizedBox(height: 10,),
              const Text("Delete Account Permanently !", textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),),
              const Text("All your data will be deleted permanently", textAlign: TextAlign.center, style: TextStyle(fontSize: 12),),

              InkWell(
                onTap: ()=> deleteUserAccount(innerSetState),
                child: Container(
                  alignment: Alignment.center,
                  margin: const EdgeInsets.only(top: 10),
                  width: size.width*0.8,
                  padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 15),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: deleteLoading ? const LoadingWidget() : const Text("Delete Account", style: TextStyle(fontWeight: FontWeight.w700, color: Colors.red),),
                ),
              )
            ],
          ),
        );
      });

    });
  }

  Future<void> deleteUserAccount(StateSetter innerSetState) async {
    innerSetState(() {
      deleteLoading = true;
    });
    try {
      await FirebaseAuth.instance.currentUser!.delete();
      deleteLoading = false;
      _navigateToLogin();
    } on FirebaseAuthException catch (e) {
      if (e.code == "requires-recent-login") {
        await _reAuthenticateAndDelete(innerSetState);
      } else {
        innerSetState(() {
          deleteLoading = false;
        });
        _onPopup();
        showSnackBarMessage("Failed to delete account: ${e.message!}");
      }
    } catch (e) {
      innerSetState(() {
        deleteLoading = false;
      });
      showSnackBarMessage("An error occurred: ${e.toString()}");
    }
  }

  Future<void> _reAuthenticateAndDelete(StateSetter innerSetState) async {
    try {
      final providerData = FirebaseAuth.instance.currentUser?.providerData.first;

      if (providerData != null) {
        if (providerData.providerId == AppleAuthProvider().providerId) {
          await FirebaseAuth.instance.currentUser!.reauthenticateWithProvider(AppleAuthProvider());
        } else if (providerData.providerId == GoogleAuthProvider().providerId) {
          await FirebaseAuth.instance.currentUser!.reauthenticateWithProvider(GoogleAuthProvider());
        }
      }

      await FirebaseAuth.instance.currentUser?.delete();
      innerSetState(() {
        deleteLoading = false;
      });
      _navigateToLogin();
    } on FirebaseAuthException catch (e) {
      innerSetState(() {
        deleteLoading = false;
      });
      _onPopup();
      showSnackBarMessage("Failed to delete account: ${e.message!}");
    } catch (e) {
      innerSetState(() {
        deleteLoading = false;
      });
      showSnackBarMessage("An error occurred: ${e.toString()}");
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (ctx) => const LoginUI()), (route) => false);
  }

  showSnackBarMessage(String message){
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  _onPopup(){
    Navigator.of(context).pop();
  }
}