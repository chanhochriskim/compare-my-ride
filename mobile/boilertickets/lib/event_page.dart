import 'package:flutter/material.dart';

// Dummy Data Flag (Only visible here in the code)
const bool isUsingDummyData = true;

typedef EventData = Map<String, dynamic>;

// Enum to manage the different filter states for the Drawer
enum EventFilter {
  allEvents, // Filters the source list (All Events, My Events, Friend Events)
  myHosted,
  friendsPlans,
}

class EventPage extends StatefulWidget {
  const EventPage({super.key});

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> with TickerProviderStateMixin {
  // State to track which filter is currently selected in the Drawer
  EventFilter _currentFilter = EventFilter.allEvents; 
  
  // NEW STATE: Set to track events the user is interested in
  final Set<EventData> _interestedEvents = <EventData>{}; 

  // --- MEANINGLESS PLACEHOLDER DATA ---
  final List<EventData> myEvents = [
    {
      "title": "Adipiscing Elit Nulla",
      "date": "2025-01-01",
      "location": "Vestibulum 101",
      "description": "Fusce vitae nisi eget augue dignissim rutrum. Sed id risus sed elit.",
      "seats": 42, 
      "createdBy": "Lorem I.",
      "isHosted": true, 
      "attendees": ["You (Host)", "Quis Eget", "Ligula At", "Magna Nam"], 
    },
    {
      "title": "Amet Consectetur",
      "date": "2025-03-15",
      "location": "Pellentesque F-2",
      "description": "Curabitur eget ligula at magna. Nam nec ante sed lacus.",
      "seats": 78,
      "createdBy": "Ipsum O.",
      "isHosted": true, 
      "attendees": ["You (Host)", "Rutrum Sed", "Risus Sed", "Elit Vitae"], 
    }
  ];

  final List<EventData> friendEvents = [
    {
      "title": "Dolor Sit Amet",
      "date": "2025-02-10",
      "location": "Tempus Building C",
      "description": "Donec tristique nisl at sapien. Mauris vitae libero.",
      "attendees": ["Quis Eget", "Ligula At", "Magna Nam"], 
      "createdBy": "Sed Id",
      "placeholder": true,
      "isHosted": false, 
    },
    {
      "title": "Vivamus Vel Erat",
      "date": "2025-04-20",
      "location": "Egestas Park",
      "description": "Proin auctor, sem in scelerisque placerat. Non augue.",
      "attendees": ["Rutrum Sed", "Risus Sed", "Elit Vitae"], 
      "createdBy": "Risus Sed",
      "isHosted": false, 
    }
  ];
  // ------------------------------------

  late final List<EventData> allEvents = [...myEvents, ...friendEvents];

  // NEW FUNCTION: Toggle interest status
  void _toggleInterested(EventData event) {
    setState(() {
      if (_interestedEvents.contains(event)) {
        _interestedEvents.remove(event);
      } else {
        _interestedEvents.add(event);
      }
    });
  }

  // Helper function to get the list filtered by the Drawer selection
  List<EventData> _getFilteredEvents() {
    switch (_currentFilter) {
      case EventFilter.allEvents:
        return allEvents;
      case EventFilter.myHosted:
        return myEvents;
      case EventFilter.friendsPlans:
        return friendEvents;
    }
  }

  List<EventData> _getAttendingEvents() {
    final filteredList = _getFilteredEvents();
    // For the dummy data, we'll continue to return all items except the first one 
    return filteredList.length > 1 ? filteredList.sublist(1) : [];
  }
  
  // Helper function to get the title for the AppBar
  String _getAppBarTitle() {
    switch (_currentFilter) {
      case EventFilter.allEvents:
        return "All Events"; 
      case EventFilter.myHosted:
        return "My Events"; 
      case EventFilter.friendsPlans:
        return "Friend Events"; 
    }
  }

  void _showEventDetails(EventData event) {
    final bool isMyHostedEvent = event["isHosted"] as bool? ?? false;
    final bool hasAttendeeList = event.containsKey("attendees"); 
    final bool shouldShowTicketButton = false; 

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.3,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      event["title"] as String? ?? "A Gathering",
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 20),
                        const SizedBox(width: 8),
                        Text(event["date"] as String? ?? "Date Unknown", style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 20),
                        const Icon(Icons.location_on, size: 20),
                        const SizedBox(width: 8),
                        Text(event["location"] as String? ?? "Location Not Set", style: const TextStyle(fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text("Event Description:", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(event["description"] as String? ?? "No detailed description provided for this event.", style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 10),
                    Text("Hosted by: ${event["createdBy"] as String? ?? "Anonymous"}"),
                    
                    if (hasAttendeeList)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Attendees:"), 
                          Text( (event["attendees"] as List<String>?)?.join(', ') ?? 'No attendees listed')
                        ],
                      )
                    else
                      Text("Tickets Remaining: ${event["seats"] ?? 'TBD'}"),
                      
                    const SizedBox(height: 30),

                    if (shouldShowTicketButton)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Sending you to the ticket portal for ${event["title"]}...")),
                            );
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.shopping_cart),
                          label: const Text("Get Tickets", style: TextStyle(fontSize: 18)),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                        ),
                      ),
                      
                    SizedBox(height: MediaQuery.of(context).padding.bottom + 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void createEvent() {
    final titleController = TextEditingController();
    final dateController = TextEditingController();
    final locationController = TextEditingController();
    final descriptionController = TextEditingController();
    final seatsController = TextEditingController();
    final userController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Plan a New Event", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Event Title"),
              ),
              TextField(
                controller: dateController,
                decoration: const InputDecoration(labelText: "When is the event? (e.g., Dec 20)"),
              ),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: "Where is it happening?"),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: "Briefly describe the event"),
              ),
              TextField(
                controller: seatsController,
                decoration: const InputDecoration(labelText: "Total capacity (e.g., 50)"),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: userController,
                decoration: const InputDecoration(labelText: "Your Name (Optional)"),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.isEmpty) {
                    Navigator.pop(context);
                    return;
                  }

                  setState(() {
                    myEvents.add({
                      "title": titleController.text,
                      "date": dateController.text,
                      "location": locationController.text,
                      "description": descriptionController.text,
                      "seats": int.tryParse(seatsController.text) ?? 0,
                      "createdBy": userController.text.isNotEmpty
                          ? userController.text
                          : "Organizer",
                      "isHosted": true,
                      "attendees": [userController.text.isNotEmpty ? userController.text : "Organizer"],
                    });
                    allEvents.add(myEvents.last); 
                  });

                  Navigator.pop(context);
                },
                child: const Text("Post Event"),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // MODIFIED WIDGET: Added Star IconButton
  Widget buildEventCard(EventData event) {
    final bool isPlaceholder = event["placeholder"] as bool? ?? false;
    // Check if the event is currently in the interested list
    final bool isInterested = _interestedEvents.contains(event); 

    return InkWell(
      onTap: () => _showEventDetails(event),
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Event Title and Star Icon Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      event["title"] as String? ?? "Event Title Missing",
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isInterested ? Icons.star : Icons.star_border,
                      color: isInterested ? Colors.yellow.shade700 : Colors.grey,
                    ),
                    onPressed: () => _toggleInterested(event),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Date and Location Row
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16),
                  const SizedBox(width: 4),
                  Text(event["date"] as String? ?? "Date TBD"),
                  const SizedBox(width: 16),
                  const Icon(Icons.location_on, size: 16),
                  const SizedBox(width: 4),
                  Text(event["location"] as String? ?? "Location TBD"),
                ],
              ),
              const SizedBox(height: 8),
              
              // Description
              Text(isPlaceholder
                  ? "${event["description"] as String? ?? "No details."} (Friend suggested)"
                  : event["description"] as String? ?? "A brief activity description."),
              const SizedBox(height: 8),
              
              // Attendance/Tickets Info
              if (event.containsKey("attendees"))
                Text("Attending: ${(event["attendees"] as List<String>?)?.length ?? 0} people")
              else
                Text("Available Tickets: ${event["seats"] ?? 'Plenty'}"),
                
              const SizedBox(height: 8),
              Text("Host: ${event["createdBy"] as String? ?? "Someone"}"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text('Event Filters', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          ListTile(
            leading: const Icon(Icons.list),
            title: const Text('All Events'), 
            selected: _currentFilter == EventFilter.allEvents,
            onTap: () {
              setState(() {
                _currentFilter = EventFilter.allEvents;
              });
              Navigator.pop(context); 
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('My Events'), 
            selected: _currentFilter == EventFilter.myHosted,
            onTap: () {
              setState(() {
                _currentFilter = EventFilter.myHosted;
              });
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.group),
            title: const Text("Friend Events"), 
            selected: _currentFilter == EventFilter.friendsPlans,
            onTap: () {
              setState(() {
                _currentFilter = EventFilter.friendsPlans;
              });
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  // Widget to display the actual list of events based on the filter
  Widget _buildEventList(List<EventData> events) {
    if (events.isEmpty) {
      return const Center(child: Text("No events found."));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return buildEventCard(event);
      },
    );
  }

  // --- BUILD METHOD ---
  @override
  Widget build(BuildContext context) {
    // UPDATED: Tab length is now 3 (All Events, Attending, Interested)
    return DefaultTabController(
      length: 3, 
      child: Scaffold(
        endDrawer: _buildDrawer(), 
        appBar: AppBar(
          title: Text(_getAppBarTitle()), 
          bottom: const TabBar(
            tabs: [
              Tab(text: "All Events"),
              Tab(text: "Attending"), 
              // NEW TAB
              Tab(text: "Interested"),
            ],
          ),
          actions: <Widget>[
            Builder(
              builder: (context) {
                return IconButton(
                  icon: const Icon(Icons.menu), 
                  onPressed: () {
                    Scaffold.of(context).openEndDrawer(); 
                  },
                );
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: createEvent,
          child: const Icon(Icons.add),
          tooltip: "Create a new event",
        ),
        // UPDATED: TabBarView now has 3 children
        body: TabBarView(
          children: [
            // Tab 1: All Events (filtered by Drawer selection)
            _buildEventList(_getFilteredEvents()),

            // Tab 2: Attending Events 
            _buildEventList(_getAttendingEvents()),
            
            // Tab 3: Interested Events (using the new Set)
            _buildEventList(_interestedEvents.toList()),
          ],
        ),
      ),
    );
  }
}