import "package:flutter/material.dart";
import "package:boilertickets/ui_elements.dart";
import 'package:boilertickets/event_page.dart';
import "dart:developer" as developer;


class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

void changeFirstName() {
  developer.log("First Name changed");
}

void changeLastName() {
  developer.log("Last Name changed");
}

void changeEmail() {
  developer.log("Email changed");
}

void changeLogin() {
  developer.log("Login changed");
}

void changePassword() {
  developer.log("Password changed");
}

void signup(BuildContext context) {
  developer.log("Sign up");
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const EventPage()),
  );
}


class _SignupPageState extends State<SignupPage> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final loginController = TextEditingController();
  final passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        padding: EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          children: [
            Text("WELCOME", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: "Inter"),),
            BoilerTicketsTextField(controller: firstNameController, hintText: "First Name", onChanged: (_) => changeFirstName(), isObscured: false),
            BoilerTicketsTextField(controller: lastNameController, hintText: "Last Name", onChanged: (_) => changeLastName(), isObscured: false),
            BoilerTicketsTextField(controller: emailController, hintText: "Email", onChanged: (_) => changeEmail(), isObscured: false),
            BoilerTicketsTextField(controller: loginController, hintText: "Login", onChanged: (_) => changeLogin(), isObscured: false),
            BoilerTicketsTextField(controller: passwordController, hintText: "Password", onChanged: (_) => changePassword(), isObscured: true),
            BoilerTicketsButton(text: "Register", onPressed: () => signup(context)),
          ],
        ),
      ),
    );
  }
}