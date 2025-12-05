import 'package:events_api/events_api.dart';
import 'package:flutter/material.dart';
import 'package:boilertickets/api_handler.dart';
import 'dart:developer' as developer;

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
    final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
    developer.log("Fetching hosting events");
    api.hostingGet().then((response) {
      setState(() {
        events = response.data!.toList();
      });
      developer.log("Hosting events: ${events.length}");
    });
  }

  void qnaDialog(BuildContext context, String eventId) {
    final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          String info = "";
          return Dialog(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Send message to event attendees",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: "Inter"),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: "Enter message",
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            info = value;
                          },
                        ),
                      ),
                      SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          if (info.isNotEmpty) {
                            api.eventIdMessagePost(
                              eventId: eventId,
                              eventMassMessage: EventMassMessage(
                                (b) => b..message = info
                              ),
                            ).then((response) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Message sent successfully')),
                              );
                            }).catchError((error) {
                              developer.log("Error sending message: $error");
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed to send message'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            });
                          }
                        },
                        icon: Icon(Icons.send),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Cancel'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("My Events")),
      body: (events.isNotEmpty) ? ListView.builder(
          itemCount: events.length,
          itemBuilder: (context, index) {
            return ListTile(
              title: Text(events[index].name),
              onTap: () {
                qnaDialog(context, events[index].eventId!);
              },
            );
          },
        ) : Center(child: Text("No events found"))
    );
  }
}