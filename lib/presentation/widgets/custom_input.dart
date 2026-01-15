import 'package:cldadmin/config/app_color.dart';
import 'package:flutter/material.dart';

class CustomInputField extends StatelessWidget {
  final TextEditingController? controller;
  final bool isLandscape;
  final String hintText;
  final bool isPasswordField;
  final IconData iconData;
  const CustomInputField({
    super.key,
    this.controller,
    required this.isLandscape,
    required this.hintText,
    required this.isPasswordField,
    required this.iconData,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: isPasswordField,
      style: TextStyle(color: AppColor.white, fontSize: isLandscape ? 12 : 16),
      decoration: InputDecoration(
        label: Text(
          hintText,
          style: TextStyle(
            color: AppColor.white,
            fontSize: isLandscape ? 12 : 16,
          ),
        ),
        suffixIcon: Icon(iconData, color: AppColor.white),
        hintStyle: TextStyle(
          color: AppColor.darkGray,
          fontSize: isLandscape ? 12 : 16,
        ),
        fillColor: Color(0xff1b2228),
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: AppColor.darkGray),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColor.white.withAlpha(100)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColor.white),
        ),
      ),
    );
  }
}
