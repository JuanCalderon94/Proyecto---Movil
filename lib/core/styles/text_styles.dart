import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';

class AppTextStyles {
  static TextStyle h1 = TextStyle(
    fontSize: 32,
    color: AppColors.primaryDark,
    fontWeight: FontWeight.bold,
  );
  static TextStyle h1Invert = TextStyle(
    fontSize: 32,
    color: Colors.white,
    fontWeight: FontWeight.bold,
  );

  static TextStyle h2 = TextStyle(fontSize: 18, color: const Color(0xFF2D3E56));
  static TextStyle h2Invert = TextStyle(fontSize: 18, color: Colors.white);
  static TextStyle h3 = TextStyle(
    fontSize: 18,
    color: const Color(0xFF2D3E56),
    fontWeight: FontWeight.bold,
    fontFamily: 'Courier',
  );
}
