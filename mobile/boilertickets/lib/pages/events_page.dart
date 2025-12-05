import 'package:events_api/events_api.dart';
import 'package:flutter/material.dart';
import 'package:boilertickets/api_handler.dart';

class EventsPage extends StatefulWidget {
  EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  List<EventDTO> events = <EventDTO>[];
  @override
  void initState() {
    super.initState();
    final api = ApiHandler.instance!.SocialApiHandle.getDefaultApi();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("My Events")),
      body: ListView.builder(
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(events[index].name),
            //onTap: () {
            //  Navigator.push(context, MaterialPageRoute(builder: (context) => EventPage(event: events[index])));
            //},
          );
        },
      ),
    );
  }
}