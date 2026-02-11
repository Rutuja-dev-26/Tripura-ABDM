import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class CustomToast {
  static void show(String message, {Color bgColor = Colors.black}) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: bgColor,
        textColor: Colors.white,
        fontSize: 14.0,
        timeInSecForIosWeb: 1
    );
  }
  static void showSuccess(String message) {
    Fluttertoast.showToast(
      msg: "✅ $message",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.green.shade600,
      textColor: Colors.white,
      fontSize: 14.0,
      timeInSecForIosWeb: 1,
    );
  }
}

