import "package:boilertickets/api.dart";
import "package:flutter/material.dart";
import "package:boilertickets/ui_elements.dart";
import "dart:developer" as developer;
import "package:boilertickets/signup_page.dart";
import "package:boilertickets/ui_variables.dart";
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:boilertickets/ticket_page.dart';
import 'package:boilertickets/event_page.dart';

import "dart:async";

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

void changeEmail() {
  developer.log("Email changed");
}

void changePassword() {
  developer.log("Password changed");
}

Future<void> login(BuildContext context, String email, String password) async {
  developer.log("Login");

  final api = DefaultApi();
  try {
    final response = await api.loginPost(
      AuthRequest(email: email, password: password),
    );
    developer.log(response.toString());
    authToken = response!.message!;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TicketPage()),
    );
  } catch (e) {
    developer.log(e.toString());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Login failed. Please check your credentials.",
              textAlign: TextAlign.center,
              style: TextStyle(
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: UIVariables.errorColor,
      ),
    );
    return;
  }
}

void signup(BuildContext context) {
  developer.log("Sign up");
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const SignupPage()),
  );
}

void signinWithGoogle() {
  developer.log("Sign in with Google");
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
      if (!isAllowed) {
        AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    return Scaffold(
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        padding: EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          children: [
            Text(
              "WELCOME BACK TO",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: "Inter",
              ),
            ),
            Image.asset("assets/images/boiler_tickets_log_wide_trimmed.png"),
            BoilerTicketsTextField(
              controller: emailController,
              hintText: "Login",
              onChanged: (_) => changeEmail(),
              isObscured: false,
            ),
            BoilerTicketsTextField(
              controller: passwordController,
              hintText: "Password",
              onChanged: (_) => changePassword(),
              isObscured: true,
            ),
            BoilerTicketsButton(
              text: "Sign in",
              onPressed: () =>
                  login(context, emailController.text, passwordController.text),
              bgColor: UIVariables.secondaryButtonColor,
              textColor: UIVariables.buttonTextColor,
            ),
            BoilerTicketsButton(
              text: "Sign in with Google",
              onPressed: () => signinWithGoogle(),
              bgColor: UIVariables.googleButtonColor,
              textColor: UIVariables.buttonTextColor,
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Text(
                "First time with us?",
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: "Inter",
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.left,
              ),
            ),
            BoilerTicketsButton(
              text: "Register",
              onPressed: () => signup(context),
              bgColor: UIVariables.buttonAccentColor,
              textColor: UIVariables.buttonTextColor,
            ),
            BoilerTicketsButton(
              text: "Go to Events",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EventPage()),
                );
              },
              bgColor: UIVariables.secondaryButtonColor,
              textColor: UIVariables.buttonTextColor,
            ),
          ],
        ),
      ),
    );
  }
}
