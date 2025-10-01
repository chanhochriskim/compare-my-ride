import "package:flutter/material.dart";
import "package:boilertickets/ui_elements.dart";
import "dart:developer" as developer;
import "package:boilertickets/signup_page.dart";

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

void login(BuildContext context) {
  //developer.log("Login");
  Navigator.push(context, MaterialPageRoute(builder: (context) => const SignupPage()));
}

void signup() {
  developer.log("Sign up");
}

void signinWithGoogle() {
  developer.log("Sign in with Google");
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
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
            Text("WELCOME BACK TO", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: "Inter"),),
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
            BoilerTicketsButton(text: "Sign in", onPressed: () => login(context)),
            BoilerTicketsButton(text: "Sign in with Google", onPressed: () => signinWithGoogle()),
            SizedBox(width: MediaQuery.of(context).size.width, child: Text("First time with us?", style: TextStyle(fontSize: 12, fontFamily: "Inter"), textAlign: TextAlign.left)),
            BoilerTicketsButton(text: "Register", onPressed: () => signup()),
            ],
        ),
      ),

    );
  }
}