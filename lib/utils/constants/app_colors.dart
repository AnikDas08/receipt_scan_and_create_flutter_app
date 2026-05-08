import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primaryColor = Color(0xff0094DA);
  static const Color titleColor = Color(0xff121212);
  static const Color textColor = Color(0xff333333);
  static const Color secondary = Color(0xff454545);
  static const Color background = Color(0xFFE6F3FA);
  static const Color secondaryText = Color(0xFF6A7282);

  static const Color transparent = Colors.transparent;
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color red = Colors.red;
  static const Color filledColor = Color(0xFFe7e7e7);
  static const Color textFiledColor = Color(0xFF979797);
  static const blueLight = Color(0xffe8e8f5);
  
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const List<Color> buttonGradient = [
    Color(0xFF008DFE),
    Color(0xFF00BCFC),
    Color(0xFF00D2FB),
  ];
}
