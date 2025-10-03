import "package:flutter/material.dart";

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
      decoration: InputDecoration(
        hintText: hintText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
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

  const BoilerTicketsButton({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        minimumSize: Size(MediaQuery.of(context).size.width, 50),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: Text(text),
    );
  }
}