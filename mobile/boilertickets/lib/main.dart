import 'package:flutter/material.dart';
import 'package:boilertickets/login_page.dart';
import 'package:boilertickets/ticket_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      home: const PageWrapper(),
    );
  }
}

class PageWrapper extends StatefulWidget {
  const PageWrapper({super.key});

  @override
  State<PageWrapper> createState() => _PageWrapperState();
}

class _PageWrapperState extends State<PageWrapper> {
  bool loggedIn = false;

  @override
  void initState() {
    super.initState();
    this.loggedIn = checkLogin();
  }

  bool checkLogin() {
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: loggedIn ? const TicketPage() : const LoginPage(),
    );
  }
}
