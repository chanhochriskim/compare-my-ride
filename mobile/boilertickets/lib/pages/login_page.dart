
import 'package:auth_api/auth_api.dart' as AuthApi;
import 'package:dio/dio.dart';
import 'package:auth_api/src/serializers.dart' show standardSerializers;
import 'package:boilertickets/api_handler.dart';
import 'package:events_api/events_api.dart';
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:boilertickets/ui_elements.dart";
import "package:boilertickets/pages/signup_page.dart";
import "package:boilertickets/ui_variables.dart";
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:boilertickets/pages/ticket_page.dart';
import 'package:boilertickets/pages/event_page.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'dart:developer' as dev;
import "dart:async";

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

void changeEmail() {
  dev.log("Email changed");
}

void changePassword() {
dev.log("Password changed");
}

void showErrorBanner(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error, color: Colors.white),
          SizedBox(width: 8),
          Text(
            message,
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
}

Future<void> login(BuildContext context, String email, String password) async {
  dev.log("Login");

  final api = ApiHandler.instance!.AuthApiHandle.getDefaultApi();
  try {
    final authReq = AuthApi.AuthRequest(
      (b) => b
        ..email = email
        ..password = password,
    );
    final response = await api.loginPost(authRequest: authReq);
    dev.log(response.toString());
    String authToken = response.data!.message!;
    ApiHandler.instance!.setBearerAuth(authToken);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TicketPage()),
    );
  } catch (e) {
    dev.log(e.toString());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Incorrect login or password",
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
  dev.log("Sign up");
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const SignupPage()),
  );
}

Future<void> signInWithGoogle(BuildContext context) async {
  // Trigger the authentication flow

  final GoogleSignInAccount? googleUser = await GoogleSignIn.instance
      .authenticate();

  // Obtain the auth details from the request
  final GoogleSignInAuthentication googleAuth = googleUser!.authentication;

  // Create a new credential
  final credential = GoogleAuthProvider.credential(idToken: googleAuth.idToken);

  // Once signed in, return the UserCredential
  // await Future.doWhile(() => Firebase.apps.isEmpty);
  UserCredential userCredential = await FirebaseAuth.instance
      .signInWithCredential(credential);
  final api = ApiHandler.instance!.AuthApiHandle.getDefaultApi();
  try {
    final name = userCredential.user!.displayName!.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    api.registerWithGooglePost(
      userCreate: AuthApi.UserCreate(
        (b) => b
          ..email = userCredential.user!.email!
          ..password = "Googlele"
          ..firstname = name
          ..lastname = "Google"
          ..username = name,
      ),
    );
  } catch (error) {
    dev.log("Error registering with google");
    showErrorBanner(context, "Error registering with google");
  }

  try {
    final response = await api.loginPost(
      authRequest: AuthApi.AuthRequest(
        (b) => b
          ..email = userCredential.user!.email!
          ..password = "Googlele",
      ),
    );
    dev.log(response.toString());
    String authToken = response.data!.message!;
    ApiHandler.instance!.setBearerAuth(authToken);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TicketPage()),
    );
  } catch (error) {
    dev.log("Error signing in with google");
    showErrorBanner(context, "Error signing in");
  }
}

Future<void> fetchContacts(BuildContext context) async {
  if (!await FlutterContacts.requestPermission()) {
    showErrorBanner(context, "Permission not granted");
    return;
  }
  final contactList = await FlutterContacts.getContacts();
  dev.log(contactList.toString());
  final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
  //TODO: finish this with contacts api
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
            /*BoilerTicketsButton(
              text: "Sign in with Google",
              onPressed: () => signinWithGoogle(),
              bgColor: UIVariables.googleButtonColor,
              textColor: UIVariables.buttonTextColor,
            ),
            */
            TextButton(
              onPressed: () async => await signInWithGoogle(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).textScaler.scale(20) * 2,
                    height: MediaQuery.of(context).textScaler.scale(20) * 2,
                    child: Image.asset(
                      "assets/images/google_icon_transparent_white.png",
                    ),
                  ),
                  Text(
                    "Sign in with Google",
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: "Inter",
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              style: TextButton.styleFrom(
                backgroundColor: UIVariables.googleButtonColor,
                foregroundColor: UIVariables.buttonTextColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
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
            /*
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
            BoilerTicketsButton(
              text: "Go to Ticket Page",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TicketPage()),
                );
              },
              bgColor: UIVariables.secondaryButtonColor,
              textColor: UIVariables.buttonTextColor,
            ),
            */
            BoilerTicketsButton(
              text: "Fetch Contacts",
              onPressed: () => fetchContacts(context),
              bgColor: UIVariables.secondaryButtonColor,
              textColor: UIVariables.buttonTextColor,
            )
          ],
        ),
      ),
    );
  }
}
