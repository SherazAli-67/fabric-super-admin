import 'package:flutter/material.dart';

import '../../constants/styles_colors.dart';

class AppTextField extends StatefulWidget{
  final TextEditingController controller;
  final String hintText;
  final bool isPassword;
  final bool readOnly;
  // final String titleTxt;
  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.isPassword = false,
    this.readOnly = false,
    // required this.titleTxt,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool showPassword = false;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: TextInputType.text,
      style: hintTextStyle.copyWith(color: Colors.black),
      // cursorColor: primaryColor,
      onTapOutside: (val) => FocusManager.instance.primaryFocus!.unfocus(),
      obscureText: widget.isPassword && !showPassword,
      readOnly: widget.readOnly,
      decoration: InputDecoration(
          fillColor: Colors.white,
          hintText: widget.hintText,
          suffixIcon: widget.isPassword ? IconButton(onPressed: ()=> setState(() =>showPassword = !showPassword), icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility)): null,
          hintStyle: hintTextStyle,
          filled: true,
          contentPadding:const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
          enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: borderColor,
              ),
              borderRadius: BorderRadius.circular(10)
          ),

          focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: borderColor,
              ),
              borderRadius: BorderRadius.circular(15)
          )
      ),
    );
  }
}