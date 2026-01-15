import 'package:cldadmin/config/app_color.dart';
import 'package:flutter/material.dart';

class CustomContainer extends StatelessWidget {
  final bool isLandscape;
  final Widget child;
  final Color backgroundColor;
  const CustomContainer({
    super.key,
    required this.isLandscape,
    required this.child,
    this.backgroundColor = AppColor.darkGray,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isLandscape ? 8.0 : 16.0),
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.white, width: 1),
      ),
      child: child,
    );
  }
}
