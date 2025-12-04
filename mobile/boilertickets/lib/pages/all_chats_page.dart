import 'package:boilertickets/api_handler.dart';
import 'package:boilertickets/pages/chat_page.dart';
import 'package:chats_api/chats_api.dart';
import 'package:flutter/material.dart';
import 'dart:developer' as developer;

class AllChatsPage extends StatefulWidget {
  @override
  _AllChatsPageState createState() => _AllChatsPageState();
}

class ChatItem {
  SimpleChat? chat;
  String? username1;
  String? username2;
  ChatItem(this.chat, this.username1, this.username2);
}

class _AllChatsPageState extends State<AllChatsPage> {
  List<ChatItem> chats = [
    ChatItem(
      SimpleChat(
        (SimpleChatBuilder builder) => builder
          ..memberId1 = '11111111-1111-1111-1111-111111111111'
          ..memberId2 = '22222222-2222-2222-2222-222222222222'
          ..chatId = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
      ),
      'John Doe',
      'Jane Doe',
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (authToken == null || authToken!.isEmpty) {
      developer.log("Cannot fetch chats: User not authenticated");
      return;
    }
    final api = ApiHandler.instance!.ChatsApiHandle.getDefaultApi();
    developer.log("Loading chat list");
    api.rootGet().then((response) {
      setState(() {
        var responseList = response.data!.toList();
        final socialApi = ApiHandler.instance!.SocialApiHandle.getDefaultApi();
        for (var chat in responseList) {
          socialApi.userIdGet(userId: chat.memberId1).then((response) {
            socialApi.userIdGet(userId: chat.memberId2).then((response2) {
              setState(() {
                chats.add(
                  ChatItem(
                    chat,
                    response.data!.username!,
                    response2.data!.username!,
                  ),
                );
              });
            });
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('All Chats')),
      body: ListView.builder(
        itemCount: chats.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(
              chats[index].username1! + " " + chats[index].username2!,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatPage(
                    chatId: chats[index].chat!.chatId!.toString(),
                    username1: chats[index].username1!,
                    username2: chats[index].username2!,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
