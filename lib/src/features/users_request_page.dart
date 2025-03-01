import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../constants/strings.dart';
import '../constants/styles_colors.dart';
import '../model/user_request.dart';
import '../utils/utility.dart';
import 'widgets/loading_widget.dart';

class UsersRequestPage extends StatefulWidget{
  const UsersRequestPage({super.key});

  @override
  State<UsersRequestPage> createState() => _UsersRequestPageState();
}

class _UsersRequestPageState extends State<UsersRequestPage> with TickerProviderStateMixin{
  late TabController controller;

  late CollectionReference userRequestsRef;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    controller = TabController(length: 2, vsync: this);
    userRequestsRef = FirebaseFirestore.instance.collection(codeRequestCollection);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    controller.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text("User requests", style: headingTextStyle.copyWith(fontWeight: FontWeight.w500),),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TabBar(
                controller: controller,
                tabs: const [
                  Tab(text: "Pending",),
                  Tab(text: "Approved",)
                ]),
            const SizedBox(height: 20,),
            Expanded(child: StreamBuilder(
              stream: userRequestsRef.snapshots(),
              builder: (ctx, snapshot){
                if(snapshot.hasData && snapshot.data != null){

                  List<Map<String, dynamic>> requestsMap = snapshot.data!.docs.map((e){
                    Map<String,dynamic> map =  e.data() as Map<String, dynamic>;
                    return {
                      docIDKey: e.id,
                      userKey: UserRequest.fromMap(map)
                    };
                  }).toList();


                  List<Map<String, dynamic>> approvedReq = requestsMap.where((element) => element[userKey].isApproved == true).toList();
                  List<Map<String, dynamic>> pendingReq = requestsMap.where((element) {
                    bool isRejected = element[userKey].isRejected ?? false;
                    return element[userKey].isApproved == false && !isRejected;
                  }).toList();

                  debugPrint("Pending length: ${pendingReq.length}");
                  return TabBarView(controller: controller, children: [
                    PendingApprovedWidget(userRequests: pendingReq, comingForPending : true),
                    PendingApprovedWidget(userRequests: approvedReq)
                  ]);
                }
                return const LoadingWidget();
              },
              ),
            )
          ],
        )
      ),
    );
  }

}

class PendingApprovedWidget extends StatelessWidget{
  final List<Map<String, dynamic>> userRequests;
  final bool isPendingRequest;
  final bool comingForPending;
  const PendingApprovedWidget({super.key, required this.userRequests, this.isPendingRequest = false, this.comingForPending = false});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ListView.builder(
          itemCount: userRequests.length,
          itemBuilder: (ctx, index) {
            UserRequest user = userRequests[index][userKey];
            String docID = userRequests[index][docIDKey];

            return comingForPending
                ? _buildUserItem(user, docID)
                : Slidable(
                endActionPane:  ActionPane(
                  extentRatio: 0.1,
                  motion: const ScrollMotion(),
                  children: [

                    Builder(
                      builder: (cont) {
                        return ElevatedButton(
                          onPressed: () async{
                            await deleteUser(docID);
                            // Slidable.of(cont)!.close();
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
                child: _buildUserItem(user, docID));
          }),
    );
  }

  Column _buildUserItem(UserRequest user, String docID) {
    return Column(
          children: [
            ListTile(
                    leading: CircleAvatar(
            backgroundColor: Utility.getRandomColor(),
            child: Text(Utility.getNameBeginning(user.requestedByUserName),style: mediumTextStyle.copyWith(color: Colors.white),),
                    ),
                    title: Text(user.requestedByUserName),
                    subtitle: Text(Utility.getFormattedDate(user.dateTime)),
              trailing: comingForPending ?  SizedBox(
                width: 200,
                child: Row(
                  children: [
                    Expanded(child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.circular(45),
                        color: Colors.green,
                      ),
                      child: IconButton(onPressed: ()=> onApproveClick(requestedUserID: docID), icon: const Icon(Icons.done, color: Colors.white, size: 35,),),
                    )),
                    Expanded(child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.redAccent,
                      ),
                      child: IconButton(onPressed: ()=> onRejectClick(requestedUserID: docID), icon: const Icon(Icons.close, color: Colors.white,),),
                    )),
                  ],
                ),
              ) : null
            ),
            const Divider()
          ],
        );
  }

  void onApproveClick({required String requestedUserID}) async{
    debugPrint("onApprove click");
    await FirebaseFirestore.instance.collection(codeRequestCollection).doc(requestedUserID).update({"isApproved": true});

  }
  void onRejectClick({required String requestedUserID}) async{
    await FirebaseFirestore.instance.collection(codeRequestCollection).doc(requestedUserID).update({"isRejected": true});
  }

  Future<void> deleteUser(String userID)async{
    await FirebaseFirestore.instance.collection(codeRequestCollection).doc(userID).delete();

  }
}