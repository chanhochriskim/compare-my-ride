import 'package:boilertickets/api_handler.dart';
import 'package:boilertickets/variables.dart';
import 'package:flutter/material.dart';
import 'package:chat_bubbles/chat_bubbles.dart';
import 'package:chats_api/chats_api.dart';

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
  late TextEditingController _messageController;
  @override
  void initState() {
    super.initState();
    final api = ApiHandler.instance!.ChatsApiHandle.getDefaultApi();
    api.chatsChatIdMessagesGet(chatId: widget.chatId).then((response) {
      setState(() {
        messages = response.data!.toList();
      });
    });
  }
  void sendMessage(String message) {
    final messageDTO = MessageDTO((MessageDTOBuilder builder) {
      builder
        ..chatId = widget.chatId
        ..senderId = Variables.userId
        ..message = message
        ..build();
    });
    final api = ApiHandler.instance!.ChatsApiHandle.getDefaultApi();
    api.chatsChatIdMessagesPost(chatId: widget.chatId, messageDTO: messageDTO).then((response) {
      setState(() {
        messages.add(messageDTO);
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
        children: [
          for (var message in messages)
            BubbleSpecialThree(
              text: message.message,
              isSender: message.senderId == Variables.userId,
              color: message.senderId == Variables.userId ? Colors.blue : Colors.grey,
              textStyle: TextStyle(color: Colors.white),
              tail: true,
            ),
            TextField(
              controller: _messageController,
              onSubmitted: (value) {
                sendMessage(value);
              },
            ),
        ],
      ),
    );
  }
}