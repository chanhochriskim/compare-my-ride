import "package:auth_api/auth_api.dart" as AuthApi;
import "package:boilertickets/api_handler.dart";
import "package:flutter/material.dart";
import "package:boilertickets/ui_elements.dart";
import "package:boilertickets/ui_variables.dart";
import "dart:developer" as developer;
import "dart:async";
import 'package:awesome_notifications/awesome_notifications.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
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

  Future<void> signup() async {
    developer.log("Sign up");
    if (firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        emailController.text.isEmpty ||
        loginController.text.isEmpty ||
        passwordController.text.isEmpty) {
      AwesomeNotifications().createNotification(
        content: NotificationContent(
          channelKey: 'basic_channel',
          id: 1,
          title: "Missing fields",
          body: "No fields can be empty",
        ),
      );
      developer.log("Missing fields");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              Icon(Icons.error, color: Colors.white),
              Text(
                "No fields can be empty",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: "Inter",
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: UIVariables.errorColor,
        ),
      );
      return;
    }
    final api = ApiHandler.instance!.AuthApiHandle.getDefaultApi();
    final response = await api.registerPost(
      userCreate: AuthApi.UserCreate(
        (u) => u
          ..email = emailController.text
          ..password = passwordController.text
          ..firstname = firstNameController.text
          ..lastname = lastNameController.text
          ..username = loginController.text,
      ),
    );
    developer.log(response.toString());
  }

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final loginController = TextEditingController();
  final passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Signup Section'), centerTitle: true),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        padding: EdgeInsets.all(16),
        child: Center(
          child: Column(
            spacing: 16,
            children: [
              Text(
                "WELCOME",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Inter",
                ),
              ),
              BoilerTicketsTextField(
                controller: firstNameController,
                hintText: "First Name",
                onChanged: (_) => changeFirstName(),
                isObscured: false,
              ),
              BoilerTicketsTextField(
                controller: lastNameController,
                hintText: "Last Name",
                onChanged: (_) => changeLastName(),
                isObscured: false,
              ),
              BoilerTicketsTextField(
                controller: emailController,
                hintText: "Email",
                onChanged: (_) => changeEmail(),
                isObscured: false,
              ),
              BoilerTicketsTextField(
                controller: loginController,
                hintText: "Login",
                onChanged: (_) => changeLogin(),
                isObscured: false,
              ),
              BoilerTicketsTextField(
                controller: passwordController,
                hintText: "Password",
                onChanged: (_) => changePassword(),
                isObscured: true,
              ),
              BoilerTicketsButton(
                text: "Register",
                onPressed: () => signup(),
                bgColor: UIVariables.buttonAccentColor,
                textColor: UIVariables.buttonTextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
