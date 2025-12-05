import "package:flutter/material.dart";

class UIVariables {
  static Color backgroundColor = Colors.white;
  static Color textColor = Colors.black;
  static final ValueNotifier<Color> buttonAccentColorNotifier = ValueNotifier<Color>(Color(0xFFCFB991));
  static Color get buttonAccentColor => buttonAccentColorNotifier.value;
  static set buttonAccentColor(Color color) => buttonAccentColorNotifier.value = color;
  static Color buttonTextColor = Colors.white;
  static Color secondaryButtonColor = Color(0xFF7AD95A);
  static Color googleButtonColor = Color(0xFF4285F4);
  static Color textFieldBgColor = Color(0xFFD9D9D9);
  static Color textFieldTextColor = Color(0xFF8E8E8E);
  static Color errorColor = Color(0xFFFF6969);
}