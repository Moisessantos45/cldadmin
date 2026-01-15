import 'package:cldadmin/config/app_color.dart';
import 'package:cldadmin/main.dart';
import 'package:flutter/material.dart';

void showGlobalSnackBar(String msg, {bool isError = false}) {
  messageKey.currentState?.showSnackBar(
    SnackBar(
      content: Text(
        msg,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      backgroundColor: isError ? Colors.red : AppColor.accentBlue,
    ),
  );
}
