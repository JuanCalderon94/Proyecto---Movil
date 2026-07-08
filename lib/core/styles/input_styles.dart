import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';

class AppInputStyles {
  static InputDecoration defaultInput({
    required String label,
    Color bgColor = const Color(0x00000000),
    Widget? suffix,
    bool isPassword = false,
    required bool obscureText,
    required VoidCallback? onToggleObscure,
  }) {
    return InputDecoration(
      label: Text(label),
      filled: true,
      fillColor: bgColor == const Color(0x00000000)
          ? AppColors.primaryLight.withValues(alpha: 0.018)
          : bgColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      // Rounded, soft shadowed border
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: Colors.transparent),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: AppColors.primary, width: 2),
      ),
      suffixIcon: isPassword
          ? IconButton(
              icon: Icon(
                obscureText ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey[600],
              ),
              onPressed: onToggleObscure,
            )
          : suffix,
      //labelStyle: TextStyle(color: Colors.red),
      //floatingLabelStyle: TextStyle(color: Colors.green),
      //floatingLabelBehavior: FloatingLabelBehavior.never,
    );
  }
}
