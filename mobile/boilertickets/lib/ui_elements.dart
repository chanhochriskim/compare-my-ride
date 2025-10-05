import "package:flutter/material.dart";
import "package:boilertickets/ui_variables.dart";

class BoilerTicketsTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final Function(void) onChanged;
  final bool isObscured;

  const BoilerTicketsTextField({super.key, required this.controller, required this.hintText, required this.onChanged, required this.isObscured});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: TextStyle(color: UIVariables.textFieldTextColor, fontSize: 14, fontFamily: "Inter", fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        hintStyle: TextStyle(color: UIVariables.textFieldTextColor, fontSize: 14, fontFamily: "Inter", fontWeight: FontWeight.bold),
        hintText: hintText,
        filled: true,
        fillColor: UIVariables.textFieldBgColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: onChanged,
      obscureText: isObscured,
    );
  }
}

class BoilerTicketsButton extends StatelessWidget {
  final String text;
  final Function() onPressed;
  final Color bgColor;
  final Color textColor;

  const BoilerTicketsButton({super.key, required this.text, required this.onPressed, required this.bgColor, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        minimumSize: Size(MediaQuery.of(context).size.width, 50),
        backgroundColor: bgColor,
        foregroundColor: textColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: Text(text, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: "Inter"),),
    );
  }
}