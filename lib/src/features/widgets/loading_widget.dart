import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class LoadingWidget extends StatelessWidget{
  const LoadingWidget({super.key, this.color = Colors.white});
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Platform.isIOS
        ?  Center(
            child: CupertinoActivityIndicator(
              color: color,
            ),
          )
        :  Center(
            child: CircularProgressIndicator(
              color: color,
            ),
          );
  }
}