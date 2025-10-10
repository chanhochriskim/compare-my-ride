import 'package:flutter/material.dart';

class EventPage extends StatefulWidget {
  const EventPage({super.key});

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  final List<Map<String, dynamic>> events = [
    {
      "title": "Live Concert Night",
      "date": "Dec 10, 2025",
      "location": "West Lafayette",
      "description": "Join us for an unforgettable night of live music!",
      "seats": 100,
      "createdBy": "John Doe", // sample user
    }
  ];

  void createEvent() {
    final titleController = TextEditingController();
    final dateController = TextEditingController();
    final locationController = TextEditingController();
    final descriptionController = TextEditingController();
    final seatsController = TextEditingController();
    final userController = TextEditingController(); // Who created the event

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Event Name"),
              ),
              TextField(
                controller: dateController,
                decoration: const InputDecoration(labelText: "Date"),
              ),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: "Location"),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
              TextField(
                controller: seatsController,
                decoration: const InputDecoration(labelText: "Number of Seats"),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: userController,
                decoration: const InputDecoration(labelText: "Created By"),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.isEmpty) return;

                  setState(() {
                    events.add({
                      "title": titleController.text,
                      "date": dateController.text,
                      "location": locationController.text,
                      "description": descriptionController.text,
                      "seats": int.tryParse(seatsController.text) ?? 0,
                      "createdBy": userController.text.isNotEmpty
                          ? userController.text
                          : "John Doe", // default sample user
                    });
                  });

                  Navigator.pop(context);
                },
                child: const Text("Add Event"),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Events")),
      floatingActionButton: FloatingActionButton(
        onPressed: createEvent,
        child: const Icon(Icons.add),
        tooltip: "Create Event",
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event["title"]!,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16),
                      const SizedBox(width: 4),
                      Text(event["date"]!),
                      const SizedBox(width: 16),
                      const Icon(Icons.location_on, size: 16),
                      const SizedBox(width: 4),
                      Text(event["location"]!),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(event["description"]!),
                  const SizedBox(height: 8),
                  Text("Seats: ${event["seats"]}"),
                  const SizedBox(height: 8),
                  Text("Created by: ${event["createdBy"]}"),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
