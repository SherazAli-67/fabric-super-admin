import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/strings.dart';
import '../model/user_request.dart';

class UserService {
  static final  userDocRef = FirebaseFirestore.instance.collection(adminCollection).doc(FirebaseAuth.instance.currentUser!.uid);
  static final userRequestsRef = FirebaseFirestore.instance.collection(codeRequestCollection);
  static final adminRequestsRef = FirebaseFirestore.instance.collection(adminCollection);

  static Stream<UserRequest> get getAdminUser {
    return userDocRef
        .snapshots()
        .map((snapshot) => UserRequest.fromMap(snapshot.data()!));
  }

  static Stream<List<UserRequest>> get getUserRequestsList {
    return  userRequestsRef
        .where("isApproved", isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((snapshot)=> UserRequest.fromMap(snapshot.data())).toList());
  }

  static Stream<List<UserRequest>> get getAdminRequestsList {
    return  adminRequestsRef
        .where("isApproved", isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((snapshot)=> UserRequest.fromMap(snapshot.data())).toList());
  }
}