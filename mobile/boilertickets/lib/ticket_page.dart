import "package:flutter/material.dart";
import "package:flutter_sliding_box/flutter_sliding_box.dart";
import "package:boilertickets/variables.dart";
import "package:boilertickets/settings_slider_box.dart";
import "package:boilertickets/friend_settings_widget.dart";

class TicketPage extends StatefulWidget {
  const TicketPage({super.key});

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // Please note that sliding box doesnt correctly work with hot reloads
    return Scaffold(
      appBar: AppBar(
        title: Text("Where to next?"),
        actions: [
          IconButton(onPressed: () => showSlidingBox(
            context: context,
            box: SlidingBox(
              body: Column(children: [SettingsSliderBox(), FriendSettingsWidget()],),
            ),
          ),
            icon: Variables.profilePicture),
        ],
      ),
      body: Column(
            children: [
              Center(child: Text("Ticket Page")),
            ],
          ),
      );
  }
}