import 'package:flutter/material.dart';

import '../../constants/styles_colors.dart';
import 'loading_widget.dart';

class PrimaryBtn extends StatelessWidget{
  final String btnText;
  final VoidCallback onTap;
  final bool isLoading;
  const PrimaryBtn({super.key,
    required this.btnText,
    required this.onTap,
    this.isLoading = false
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: isLoading
          ? const LoadingWidget()
          : Text(
              btnText,
              style: headingTextStyle.copyWith(color: Colors.white),
            ),
    );
  }
}