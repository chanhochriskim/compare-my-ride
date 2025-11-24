import 'package:flutter/material.dart';
import 'package:chats_api/chats_api.dart';
import 'package:chat_bubbles/chat_bubbles.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class BoilerTicketsMessage {
  final String text;
  final String sender;
  final DateTime time;

  BoilerTicketsMessage({
    required this.text,
    required this.sender,
    required this.time,
  });
}

class _ChatPageState extends State<ChatPage> {
  final List<BoilerTicketsMessage> messages = [
    BoilerTicketsMessage(
      text: 'Hello, how are you?',
      sender: 'John',
      time: DateTime.now(),
    ),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat'),
      ),
      body: Column(
        children: [
          for (var message in messages)
            BubbleSpecialThree(
              text: message.text,
              isSender: true,
              color: Colors.blue,
              textStyle: TextStyle(color: Colors.white),
              tail: true,
            ),
        ],
      ),
    );
  }
}