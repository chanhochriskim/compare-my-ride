import 'package:boilertickets/api_handler.dart';
import 'package:boilertickets/pages/chat_page.dart';
import 'package:chats_api/chats_api.dart';
import 'package:flutter/material.dart';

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
  List<ChatItem>? chats;

  @override
  void initState() {
    super.initState();
    final api = ApiHandler.instance!.ChatsApiHandle.getDefaultApi();
    api.chatsGet().then((response) {
      setState(() {
        var responseList = response.data!.toList();
        final socialApi = ApiHandler.instance!.SocialApiHandle.getDefaultApi();
        for (var chat in responseList) {
        socialApi.userIdGet(userId: chat.memberId1).then((response) {
          socialApi.userIdGet(userId: chat.memberId2).then((response2) {
          setState(() {
              chats!.add(ChatItem(chat, response.data!.username!, response2.data!.username!));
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
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(chats![index].username1! + " " + chats![index].username2!),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => ChatPage(chatId: chats![index].chat!.chatId!.toString(), username1: chats![index].username1!, username2: chats![index].username2!)));
            },
          );
        },
      ),
    );
  }
}