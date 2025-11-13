import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constants/strings.dart';
import '../../model/user_request.dart';

part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthCubit extends Cubit<AuthenticationState> {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  AuthCubit() : super(AuthenticationInitial());

  String? verificationID;


  void signInWithEmailPassword(String email, String password,) async {
    emit(SigningIn());
    try{
      UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
      if(userCredential.user != null){
        String userID = userCredential.user!.uid;
        DocumentSnapshot documentSnapshot = await FirebaseFirestore.instance
            .collection(superAdminCollection)
            .doc(userID)
            .get();
        if (documentSnapshot.exists) {
          UserRequest userRequest = UserRequest.fromMap(documentSnapshot.data() as Map<String, dynamic>);
          emit(SignedIn(userRequest: userRequest));
        }else{
          emit(SignInError(errorMessage: "No admin found"));
        }
      }

    }catch(e){
      String errorMessage = '';
      if(e is FirebaseAuthException){
        errorMessage = e.message!;
      }else if(e is FirebaseException){
        errorMessage = e.message!;
      }else {
        errorMessage = e.toString();
      }
      debugPrint("Error while auth signup: ${errorMessage}");
      emit(SignInError(errorMessage: errorMessage));
    }

  }

  void signUpWithEmailPassword({required String name, required String email, required String password,}) async {
    emit(SigningIn());
    String errorMessage = '';
    try{
      UserCredential userCredential = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);
      UserRequest userRequest = UserRequest(
          dateTime: DateTime.now().toString(),
          requestedByUserName: name,
          requestedByUserId: userCredential.user!.uid,
          isApproved: false,
          isRejected: false);

      await FirebaseFirestore.instance
          .collection(superAdminCollection)
          .doc(userCredential.user!.uid)
          .set(userRequest.toMap());
      debugPrint("AdminID: ${FirebaseAuth.instance.currentUser}");
      emit(SignedUp());
    }catch(e){
      if(e is FirebaseAuthException){
        errorMessage = e.message!;
      }else if(e is FirebaseException){
        errorMessage = e.message!;
      }else {
        errorMessage = e.toString();
      }
      emit(SignInError(errorMessage: errorMessage));
    }

  }

  void logOut() async {
    // emit(AuthLoggedOutState());
    _firebaseAuth.signOut();
  }
}
