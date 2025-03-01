import 'package:flutter/cupertino.dart';
import 'package:lottie/lottie.dart';

import '../../constants/app_icons_path.dart';

class LottieAnimWidget extends StatelessWidget{
  const LottieAnimWidget({super.key, this.anim = successAnim});

  final String anim;
  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 150, child: Lottie.asset(anim, repeat: false), );
  }

}