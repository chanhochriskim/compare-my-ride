import 'dart:io';

import 'package:boilertickets/api_handler.dart';
import 'package:flutter/material.dart';
import 'package:boilertickets/pages/login_page.dart';
import 'package:boilertickets/pages/ticket_page.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';

import 'dart:async';
import 'dart:developer' as developer;

Future<void> queryUpdates() async {
  while (authToken == null || authToken!.isEmpty) {
    await Future.delayed(Duration(seconds: 10));
  }
  final api = ApiHandler.instance!.NotificationsApiHandle.getDefaultApi();
  while (true) {
    final response = await api.notificationsGet();
    developer.log(response.toString());
    await Future.delayed(Duration(seconds: 10)); // every 10 sec
    for (var notification in response.data!) {
      developer.log(notification.toString());
      AwesomeNotifications().createNotification(
        content: NotificationContent(
          channelKey: 'basic_channel',
          id: int.parse(notification.notificationId ?? "0"),
          title: "Check out this event!",
          body: notification.message,
        ),
      );
    }
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // android emulator: 10.0.2.2 if not, localhost:8080
  String apiUrl = "";
  // Check your device's ip
  if (Platform.isAndroid) {
    apiUrl = "http://10.0.2.2:8080";;
  } else {
    apiUrl = "http://10.0.2.2:8080";
  }
  // if (Platform.isAndroid) {
  //   apiUrl = "http://192.168.4.59:8080";
  // } else {
  //   apiUrl = "http://localhost:8080";
  // }
  ApiHandler.instance = ApiHandler(apiUrl);
  runApp(const MyApp());
  AwesomeNotifications().initialize(null, [
    NotificationChannel(
      channelKey: 'basic_channel',
      channelName: 'Basic Channel',
      channelDescription: 'This channel is used for basic notifications.',
      importance: NotificationImportance.Max,
      enableLights: true,
      enableVibration: true,
      defaultColor: Color(0xFF2196F3),
      ledColor: Color(0xFFFF0000),
    ),
  ]);
  queryUpdates();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Flutter Demo', home: const PageWrapper());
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
