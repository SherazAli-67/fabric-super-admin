import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/authentication_bloc/authentication_bloc.dart';
import '../../constants/app_icons_path.dart';
import '../../constants/styles_colors.dart';
import '../../model/user_request.dart';
import '../../utils/utility.dart';
import '../home/home.dart';
import '../request_pendinng_approval.dart';
import '../widgets/app_textfield.dart';
import '../widgets/primary_btn.dart';

class LoginUI extends StatefulWidget{
  const LoginUI({super.key});

  @override
  State<LoginUI> createState() => _LoginUIState();
}

class _LoginUIState extends State<LoginUI> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController passwordController;

  bool isSignup = false;
  String signupText = "Login";
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    nameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
  }


  @override
  Widget build(BuildContext context) {
   return Scaffold(
     body: SafeArea(
       child: Row(
         children: [
           Expanded(
               flex: 3,
               child: Image.network(imageURL, fit: BoxFit.cover,)),
           Expanded(
               flex: 2,
               child: SingleChildScrollView(
                 child: Column(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                     Text(signupText, style: headingTextStyle,),
                     const SizedBox(height: 20,),
                     Padding(padding: const EdgeInsets.symmetric(horizontal: 40), child: Column(
                       children: [
                         if(isSignup)
                           AnimatedOpacity(
                             opacity: isSignup ?  1 : 0,
                             duration: const Duration(milliseconds: 300),
                             child: Column(
                               children: [
                                 AppTextField(controller: nameController, hintText: "Name"),
                                 const SizedBox(height: 15,),
                               ],
                             ),
                           ),
                         AppTextField(controller: emailController, hintText: "Email"),
                         const SizedBox(height: 15,),
                         AppTextField(controller: passwordController, hintText: "Password", isPassword: true,),
                         const SizedBox(height: 15,),
                         BlocConsumer<AuthCubit, AuthenticationState>(
                           builder: (BuildContext context, AuthenticationState state) {
                             return Padding(
                               padding: const EdgeInsets.symmetric(horizontal: 25.0),
                               child: SizedBox(
                                   height: 60,
                                   width: double.infinity,
                                   child: PrimaryBtn(btnText: isSignup ? "Sign up" : "Login", onTap: (){
                                     String name = nameController.text.trim();
                                     String email = emailController.text.trim();
                                     String password = passwordController.text.trim();
                                     if(isSignup){
                                       if(email.isEmpty || password.isEmpty || name.isEmpty){
                                         Utility.displaySuccessErrorSnackBar(context: context, title: "Please Fill in All Fields", successMessage: "Name, Email and Password fields are required for signup. Please provide complete information to proceed.", isError: true);
                                         return;
                                       }
                 
                                       BlocProvider.of<AuthCubit>(context).signUpWithEmailPassword(name: name, email: email, password: password,);
                                     }else{
                                       if(email.isEmpty || password.isEmpty ){
                                         Utility.displaySuccessErrorSnackBar(context: context, title: "Please Fill in both Fields", successMessage: "Both Email and Password fields are required for login. Please provide complete information to proceed.", isError: true);
                                         return;
                                       }
                                       BlocProvider.of<AuthCubit>(context).signInWithEmailPassword(email, password,);
                 
                                     }
                 
                                   }, isLoading: state is SigningIn,)),
                             );
                           },
                           listener: (BuildContext context, AuthenticationState state) {
                             if(state is SignInError){

                               debugPrint("State is ${state.errorMessage}");
                               Utility.displaySuccessErrorSnackBar(context: context, title: "Oops, Something Went Wrong", successMessage: "Your login attempt failed. ${state.errorMessage}.", isError: true);
                             }else if(state is SignedIn){
                               UserRequest userStatus = state.userRequest;
                               if(userStatus.isApproved){
                                 Utility.displaySuccessErrorSnackBar(context: context, title: "Welcome back!", successMessage: "You're now logged in and ready to explore. Enjoy your journey!", isError: false);
                                 Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (ctx)=> const Home()), (route) => false);
                               }else{
                                 Navigator.of(context).push(MaterialPageRoute(builder: (ctx)=>const RequestPendingApprovalPage()));
                               }
                             }else if(state is SignedUp){
                               //Send to waiting page
                               Utility.displaySuccessErrorSnackBar(context: context, title: "Welcome ${nameController.text.trim()}!", successMessage: "Your account request is pending!", isError: false);
                               Navigator.of(context).push(MaterialPageRoute(builder: (ctx)=>const RequestPendingApprovalPage()));
                             }
                           },
                         ),
                         const SizedBox(height: 20,),
                         GestureDetector(
                           onTap: ()=> setState(()=> isSignup = !isSignup),
                           child: RichText(text: TextSpan(
                             children: [
                               TextSpan(text: isSignup ? "Already have an account? " : "Don't have account? ", style: mediumTextStyle.copyWith(color: Colors.black, fontFamily: 'Roboto')),
                               TextSpan(text: isSignup ? "Login" : "Signup" , style: mediumTextStyle.copyWith(color: Colors.black, fontWeight: FontWeight.w600, fontFamily: 'Roboto')),
                             ]
                           )),
                         )
                       ],
                        ),
                      ),
                    ],
                  ),
               ))
          ],
       ),
     ),
   );
  }
}
