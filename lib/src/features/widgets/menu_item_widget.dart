import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../constants/styles_colors.dart';

class PopupMenuItemWidget extends StatelessWidget{
  final VoidCallback onTap;
  final String icon;
  final String description;
  const PopupMenuItemWidget({super.key, required this.onTap, required this.icon, required this.description});
  @override
  Widget build(BuildContext context) {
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

}