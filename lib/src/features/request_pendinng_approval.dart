import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../constants/strings.dart';
import '../constants/styles_colors.dart';
import '../model/user_request.dart';
import 'authentication/login_page.dart';
import 'home/home.dart';
import 'widgets/loading_widget.dart';
import 'widgets/lottie_anim_widget.dart';
import 'widgets/primary_btn.dart';

class RequestPendingApprovalPage extends StatefulWidget{
  const RequestPendingApprovalPage({super.key,});


  @override
  State<RequestPendingApprovalPage> createState() => _RequestPendingApprovalPageState();
}

class _RequestPendingApprovalPageState extends State<RequestPendingApprovalPage> {
  bool showUserStatus = true;
  String message = 'Verifying your login info...';
  bool verifyingUserInfo = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    checkForApproval();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
          child: verifyingUserInfo
              ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LoadingWidget(),
                  Text(
                    "Verifying user info...",
                    style: mediumTextStyle,
                    textAlign: TextAlign.center,
                  )
                ],
              ))
              : showUserStatus
              ? StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection(superAdminCollection)
                      .doc(FirebaseAuth.instance.currentUser!.uid)
                      .snapshots(),
                  builder: (ctx, snapshot) {
                    if (snapshot.hasData) {
                      UserRequest request =
                          UserRequest.fromMap(snapshot.data!.data()!);
                      if (request.isApproved) {
                        return Center(
                            child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const LottieAnimWidget(
                              anim: approvedAnim,
                            ),
                            PrimaryBtn(
                                btnText: "Let's Explore $appTitle",
                                onTap: () => Navigator.of(context)
                                    .pushAndRemoveUntil(
                                        MaterialPageRoute(
                                            builder: (ctx) => const Home()),
                                        (route) => false))
                          ],
                        ));
                      } else if (request.isRejected) {
                        return Center(
                            child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const LottieAnimWidget(
                              anim: rejectedAnim,
                            ),
                            Text(
                              "We're sorry ${request.requestedByUserName} that your request was rejected",
                              style: mediumTextStyle,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 40,),
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 40),
                              height: 60,
                              width: (double.infinity/2),
                              child: PrimaryBtn(btnText: "Back to Login", onTap: ()=> _navigateToLoginPage()),
                            )
                          ],
                        ));
                      }

                      return Center(
                          child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const LottieAnimWidget(
                            anim: pendingAnim,
                          ),
                          Text(
                            "Your request is pending ${request.requestedByUserName}",
                            style: mediumTextStyle,
                            textAlign: TextAlign.center,
                          )
                        ],
                      ));
                    } else {
                      debugPrint("User has no data");
                    }

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const LoadingWidget(
                          color: Colors.black,
                        ),
                        Text(
                          message,
                          style: smallTextStyle,
                        )
                      ],
                    );
                  },
                )
              : const LoadingWidget(color: Colors.black,),

      ),
    );
  }

  void checkForApproval() async{
    setState(()=> verifyingUserInfo = true);
    try{
      await FirebaseFirestore.instance
          .collection(superAdminCollection)
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .get()
          .then((value) {
        verifyingUserInfo = false;
        if(value.exists){
          UserRequest request = UserRequest.fromMap(value.data()!);
          if(request.isApproved){
            _navigateToHomePage();
          }else{
            showUserStatus = true;
          }
        }else{
          message = "User has been removed from the admin...";
          _navigateToLoginPage();
        }
      });
    }catch(e){
      verifyingUserInfo = false;
      _navigateToLoginPage();
    }

    setState(() {});
  }


  _navigateToLoginPage(){
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (ctx)=> const LoginUI()), (route) => false);
  }

  _navigateToHomePage(){
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (ctx)=> const Home()), (route) => false);
  }
}