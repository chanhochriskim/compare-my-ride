import 'package:boilertickets/api_handler.dart';
import 'package:boilertickets/variables.dart';
import 'package:flutter/material.dart';
import 'package:chat_bubbles/chat_bubbles.dart';
import 'package:chats_api/chats_api.dart';
import 'dart:developer' as developer;

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.chatId, required this.username1, required this.username2});
  final String chatId;
  final String username1;
  final String username2;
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
  List<MessageDTO> messages = [];
  final TextEditingController _messageController = TextEditingController();
  late DefaultApi api;
  @override
  void initState() {
    super.initState();
    api = ApiHandler.instance!.ChatsApiHandle.getDefaultApi();
    fetchMessages();
  }

  Future<void> fetchMessages() async {
    if (authToken == null || authToken!.isEmpty) {
      developer.log("Cannot fetch messages: User not authenticated");
    return;
    }
    while (true) {
    final response = await api.chatsChatIdMessagesGet(chatId: widget.chatId);
      setState(() {
        messages = response.data!.toList();
      });
      await Future.delayed(Duration(seconds: 5));
    }
  }


  void sendMessage(String message) {
    final messageDTO = MessageDTO((MessageDTOBuilder builder) {
      builder
        ..chatId = widget.chatId
        ..senderId = Variables.userId
        ..message = message;
    });
    final api = ApiHandler.instance!.ChatsApiHandle.getDefaultApi();
    api.chatsChatIdMessagesPost(chatId: widget.chatId, messageDTO: messageDTO).then((response) {
      setState(() {
        messages.add(messageDTO);
        _messageController.clear();
      });
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat between ${widget.username1} and ${widget.username2}'),
      ),
      body: Column(
        spacing: 8,
        children: [
          for (var message in messages)
            BubbleSpecialThree(
              text: message.message,
              isSender: message.senderId == Variables.userId,
              color: message.senderId == Variables.userId ? Colors.blue : Colors.grey,
              textStyle: TextStyle(color: Colors.white),
              tail: true,
            ),
            Row(spacing: 16, children: [
                Expanded(child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: "Message",
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (value) {
                  sendMessage(value);
                  setState(() {
                    messages.add(MessageDTO((MessageDTOBuilder builder) {
                    builder
                      ..chatId = widget.chatId
                      ..senderId = Variables.userId
                      ..message = value;
                    }));
                    _messageController.clear();
                  });
                },
                ),
              ),
              IconButton(onPressed: () {
                sendMessage(_messageController.text);
                setState(() {
                  messages.add(MessageDTO((MessageDTOBuilder builder) {
                    builder
                      ..chatId = widget.chatId
                      ..senderId = Variables.userId
                      ..message = _messageController.text;
                  }));
                  _messageController.clear();
                });
              }, icon: Icon(Icons.send)),
              ],
            ),
        ],
      ),
    );
  }
}