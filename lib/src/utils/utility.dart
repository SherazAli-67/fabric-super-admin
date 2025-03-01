import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../constants/styles_colors.dart';
import '../features/widgets/lottie_anim_widget.dart';
import '../features/widgets/primary_btn.dart';

class Utility {
  static void displaySuccessErrorSnackBar({required BuildContext context, required String title,  required String successMessage, required bool isError}){
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      duration: const Duration(milliseconds: 500),
        backgroundColor: isError ? Colors.red :Colors.green,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10))
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: headingTextStyle,),
            const SizedBox(height: 5,),
            Text(successMessage, style: smallTextStyle,)
          ],
        )));
  }


  static void showSuccessBottomSheet({required BuildContext context, required String title, required String description, required String btnText, required VoidCallback onTap}){
    showModalBottomSheet(
        context: context,
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LottieAnimWidget(),
            const SizedBox(height: 20,),
            Text(title, textAlign: TextAlign.center, style: headingTextStyle,),
            const SizedBox(height: 10,),
            Text(description, textAlign: TextAlign.center, style: smallTextStyle,),
            const SizedBox(height: 10,),
            Container(
              height: 60,
              width: double.infinity,
              margin:const EdgeInsets.all(10),
              child: PrimaryBtn(btnText: btnText, onTap: onTap),
            )
          ],
        ));
  }

  static void showDialog({required BuildContext context, required String title, required String description, required String btnText, required VoidCallback onTap}){
  }

  static Color getRandomColor(){
    List<Color> colors= [
      Colors.black,
      Colors.purple,
      Colors.grey,
      Colors.blue,
      Colors.amber,
      Colors.blueGrey,
      Colors.brown,
      Colors.cyan,
      Colors.lightGreen,
      Colors.orange
    ];

    Random random = Random();
    return colors[random.nextInt(colors.length)];
  }

  static String getNameBeginning(String userName){
    if(userName.isEmpty || userName.length<= 2){
      return userName;
    }
    String begin = '${userName[0]}${userName[1]}';
    return begin.toUpperCase();
  }

  static String getFormattedDate(String date){
    DateTime dateTime = DateTime.parse(date);
    return DateFormat.yMMMMEEEEd().format(dateTime);
  }
}