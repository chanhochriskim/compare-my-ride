import 'package:flutter/material.dart';

// Dummy Data Flag (Only visible here in the code)
const bool isUsingDummyData = true;
const String _currentUserName =
    "You"; // Key to identify the user in attendees list

typedef EventData = Map<String, dynamic>;

// Enum to manage the different filter states for the Drawer
enum EventFilter {
  allEvents, // Filters the source list (All Events, My Events, Friend Events)
  myHosted,
  friendsPlans,
}

// price sorting order
// low->high or vice versa
enum SortOrder { none, lowToHigh, highToLow }

class EventPage extends StatefulWidget {
  const EventPage({super.key});

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> with TickerProviderStateMixin {
  EventFilter _currentFilter = EventFilter.allEvents;
  SortOrder _currentSortOrder = SortOrder.none;

  final Set<EventData> _interestedEvents = <EventData>{};

  final List<EventData> myEvents = [
    {
      "title": "Adipiscing Elit Nulla",
      "date": "2025-01-01",
      "location": "Vestibulum 101",
      "description":
          "Fusce vitae nisi eget augue dignissim rutrum. Sed id risus sed elit.",
      "seats": 42,
      "price": 25.00, // new price tag
      "createdBy": "Lorem I. (Host)",
      "isHosted": true,
      "attendees": ["You (Host)", "Quis Eget", "Ligula At", "Magna Nam"],
      "comments": [], // will change it later dw
    },
    {
      "title": "Amet Consectetur",
      "date": "2025-03-15",
      "location": "Pellentesque F-2",
      "description": "Curabitur eget ligula at magna. Nam nec ante sed lacus.",
      "seats": 78,
      "price": 15.50, // new price tag
      "createdBy": "Ipsum O. (Host)",
      "isHosted": true,
      "attendees": ["You (Host)", "Rutrum Sed", "Risus Sed", "Elit Vitae"],
      "comments": [], // ^
    },
  ];

  final List<EventData> friendEvents = [
    {
      "title": "Dolor Sit Amet",
      "date": "2025-02-10",
      "location": "Tempus Building C",
      "description": "Donec tristique nisl at sapien. Mauris vitae libero.",
      "attendees": ["You", "Quis Eget", "Ligula At", "Magna Nam"],
      "createdBy": "Sed Id",
      "isHosted": false,
      "seats": 20,
      "price": 18.75,
      "comments": [],
    },
    {
      "title": "Vivamus Vel Erat",
      "date": "2025-04-20",
      "location": "Egestas Park",
      "description": "Proin auctor, sem in scelerisque placerat. Non augue.",
      "attendees": ["Rutrum Sed", "Risus Sed", "Elit Vitae"],
      "createdBy": "Risus Sed",
      "isHosted": false,
      "seats": 15,
      "price": 10.00,
      "comments": [],
    },
  ];

  // This should be a getter to always include newly created events:
  List<EventData> get allEvents => [...myEvents, ...friendEvents];

  void _toggleInterested(EventData event) {
    setState(() {
      if (_interestedEvents.contains(event)) {
        _interestedEvents.remove(event);
      } else {
        _interestedEvents.add(event);
      }
    });
  }

  // now it automatically filters based on current filter and sort ordering.
  List<EventData> _getFilteredEvents() {
    List<EventData> filteredList;

    switch (_currentFilter) {
      case EventFilter.allEvents:
        filteredList = [...allEvents];
        break;
      case EventFilter.myHosted:
        filteredList = [...myEvents];
        break;
      case EventFilter.friendsPlans:
        filteredList = [...friendEvents];
        break;
    }

    // sorting based on current sort order
    if (_currentSortOrder == SortOrder.lowToHigh) {
      filteredList.sort(
        (a, b) =>
            ((a["price"] ?? 0.0) as num).compareTo((b["price"] ?? 0.0) as num),
      );
    } else if (_currentSortOrder == SortOrder.highToLow) {
      filteredList.sort(
        (a, b) =>
            ((b["price"] ?? 0.0) as num).compareTo((a["price"] ?? 0.0) as num),
      );
    }

    return filteredList;
  }

  List<EventData> _getAttendingEvents() {
    // Filters all events to find those where the user is an attendee (either host or regular)
    return allEvents.where((event) {
      final List<String> attendees = event["attendees"] as List<String>? ?? [];
      return attendees.any((a) => a.contains(_currentUserName));
    }).toList();
  }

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
    final List<String> attendees = event["attendees"] as List<String>? ?? [];

    // Check if the user is an attendee (either as 'You' or 'You (Host)')
    final bool isUserAttending = attendees.any(
      (a) => a.contains(_currentUserName),
    );
    final bool shouldShowActionButton = !isMyHostedEvent;

    String actionButtonText = "Get Tickets";
    IconData actionButtonIcon = Icons.shopping_cart;
    String snackBarMessage =
        "Redirecting to ticket portal for ${event["title"] as String? ?? 'this event'}...";

    // ********* NEW LOGIC *********
    if (isUserAttending && !isMyHostedEvent) {
      actionButtonText = "My Tickets";
      actionButtonIcon = Icons.check_circle;
      snackBarMessage =
          "Displaying your ticket for ${event["title"] as String? ?? 'this event'}...";
    } else if (!isUserAttending && !isMyHostedEvent) {
      // Default 'Get Tickets' logic
      actionButtonText = "Get Tickets";
      actionButtonIcon = Icons.shopping_cart;
      snackBarMessage =
          "Redirecting to ticket portal for ${event["title"] as String? ?? 'this event'}...";
    }
    // If isMyHostedEvent is true, shouldShowActionButton is false, and no button is shown.
    // *****************************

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
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          event["date"] as String? ?? "Date Unknown",
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 20),
                        const Icon(Icons.location_on, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          event["location"] as String? ?? "Location Not Set",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Event Description:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event["description"] as String? ??
                          "No detailed description provided.",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    // price section
                    if (event.containsKey("price")) ...[
                      const Text(
                        "Ticket Price:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "\$${(event["price"] as num).toStringAsFixed(2)}",
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                    ],

                    const Divider(),
                    const SizedBox(height: 10),
                    Text(
                      "Hosted by: ${event["createdBy"] as String? ?? "Anonymous"}",
                    ),

                    if (attendees.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          const Text("Attendees:"),
                          Text(attendees.join(', ')),
                        ],
                      )
                    else
                      Text("Tickets Left: ${event["seats"] ?? 'TBD'}"),

                    const SizedBox(height: 30),

                    if (shouldShowActionButton) // Only show the button if it's NOT a hosted event
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(snackBarMessage)),
                            );
                            Navigator.pop(context);
                          },
                          icon: Icon(actionButtonIcon),
                          label: Text(
                            actionButtonText,
                            style: const TextStyle(fontSize: 18),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                        ),
                      ),
                    if (isUserAttending)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              _setReminder(event);
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.notification_add),
                            label: const Text(
                              "Remind Me",
                              style: const TextStyle(fontSize: 18),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              backgroundColor: Colors.orange,
                            ),
                          ),
                        ),
                      ),
                    // Comment Section
                    const Divider(height: 40),
                    const Text(
                      "Comments",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if ((event["comments"] as List?)?.isNotEmpty ?? false)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: (event["comments"] as List)
                            .map<Widget>(
                              (c) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4.0,
                                ),
                                child: Text("• $c"),
                              ),
                            )
                            .toList(),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text("No comments yet."),
                      ),

                    const SizedBox(height: 12),

                    StatefulBuilder(
                      builder: (context, setModalState) {
                        final TextEditingController commentController =
                            TextEditingController();

                        return TextField(
                          controller: commentController,
                          decoration: InputDecoration(
                            hintText: "Leave a comment...",
                            suffixIcon: const Icon(Icons.send),
                            border: const OutlineInputBorder(),
                          ),
                          textInputAction: TextInputAction.done,
                          onSubmitted: (text) {
                            if (text.trim().isEmpty) return;

                            setState(() {
                              (event["comments"] as List).add(
                                "$_currentUserName: $text",
                              );
                            });
                            setModalState(() {}); // refresh inside modal

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Your comment has been recorded.",
                                ),
                              ),
                            );

                            commentController.clear();
                          },
                        );
                      },
                    ),

                    SizedBox(
                      height: MediaQuery.of(context).padding.bottom + 10,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _setReminder(EventData event) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Reminder set for ${event["title"] as String? ?? 'this event'}!",
        ),
      ),
    );
  }

  void createEvent() {
    final priceController = TextEditingController();
    final titleController = TextEditingController();
    final dateController = TextEditingController();
    final locationController = TextEditingController();
    final descriptionController = TextEditingController();
    final seatsController = TextEditingController();
    final userController = TextEditingController(
      text: _currentUserName,
    ); // Pre-fill with user name

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Plan a New Event",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Event Title"),
              ),
              TextField(
                controller: dateController,
                decoration: const InputDecoration(
                  labelText: "When is the event? (e.g., Dec 20)",
                ),
              ),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: "Where is it happening?",
                ),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: "Briefly describe the event",
                ),
              ),
              TextField(
                controller: seatsController,
                decoration: const InputDecoration(
                  labelText: "Total tickets available",
                ),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(
                  labelText: "Ticket Price (\$USD)",
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),

              TextField(
                controller: userController,
                decoration: const InputDecoration(
                  labelText: "Your Name (Optional)",
                ),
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
                      "price": double.tryParse(priceController.text) ?? 0.0,
                      "createdBy": "${userController.text} (Host)",
                      "isHosted": true,
                      "attendees": ["${userController.text} (Host)"],
                    });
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

  Widget buildEventCard(EventData event) {
    final bool isPlaceholder = event["placeholder"] as bool? ?? false;
    final bool isInterested = _interestedEvents.contains(event);
    final bool showTicketsLeft = _currentFilter == EventFilter.allEvents;

    // Determine the bottom text for the event card
    String bottomText;
    if (showTicketsLeft) {
      bottomText = "Tickets Left: ${event["seats"] ?? 'Plenty'}";
    } else if (event.containsKey("attendees")) {
      bottomText =
          "Attending: ${(event["attendees"] as List<String>?)?.length ?? 0} people";
    } else {
      bottomText = "Host: ${event["createdBy"] as String? ?? "Someone"}";
    }

    return InkWell(
      onTap: () => _showEventDetails(event),
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      event["title"] as String? ?? "Event Title Missing",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isInterested ? Icons.star : Icons.star_border,
                      color: isInterested
                          ? Colors.yellow.shade700
                          : Colors.grey,
                    ),
                    onPressed: () => _toggleInterested(event),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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
              Text(
                isPlaceholder
                    ? "${event["description"] as String? ?? "No details."} (Friend suggested)"
                    : event["description"] as String? ??
                          "A brief activity description.",
              ),
              const SizedBox(height: 8),

              // show Price
              if (event.containsKey("price"))
                Text(
                  "Price: \$${(event["price"] as num).toStringAsFixed(2)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

              const SizedBox(height: 8),
              Text(bottomText),

              if (!showTicketsLeft)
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
            child: Text(
              'Event Filters',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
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
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              "Sort by Price",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.arrow_upward),
            title: const Text("Low → High"),
            selected: _currentSortOrder == SortOrder.lowToHigh,
            onTap: () {
              setState(() {
                _currentSortOrder = SortOrder.lowToHigh;
              });
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.arrow_downward),
            title: const Text("High → Low"),
            selected: _currentSortOrder == SortOrder.highToLow,
            onTap: () {
              setState(() {
                _currentSortOrder = SortOrder.highToLow;
              });
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.cancel),
            title: const Text("Clear Sorting"),
            selected: _currentSortOrder == SortOrder.none,
            onTap: () {
              setState(() {
                _currentSortOrder = SortOrder.none;
              });
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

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

  @override
  Widget build(BuildContext context) {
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
        body: TabBarView(
          children: [
            _buildEventList(_getFilteredEvents()),
            _buildEventList(_getAttendingEvents()),
            _buildEventList(_interestedEvents.toList()),
          ],
        ),
      ),
    );
  }
}
