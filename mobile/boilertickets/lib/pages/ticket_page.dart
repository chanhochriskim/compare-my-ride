import "package:boilertickets/api_handler.dart";
import "package:boilertickets/pages/friend_settings_widget.dart";
import "package:boilertickets/pages/settings_slider_box.dart";
import "package:flutter/material.dart";
import "package:flutter_sliding_box/flutter_sliding_box.dart";
import "package:boilertickets/variables.dart";
import "package:social_api/social_api.dart";
import "package:contacts_api/contacts_api.dart";
import "package:flutter_contacts/flutter_contacts.dart";
import "dart:developer" as developer;

// for making HTTP requests & decoding JSON

class TicketPage extends StatefulWidget {
  const TicketPage({super.key});

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  @override
  void initState() {
    super.initState();
    fetchEvents();
    fetchContacts(context);
    // Defer loadContacts to avoid calling during build phase
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadContacts();
    });
  }

  // dummy events data (pulling from events.py API)
  List<Map<String, String>> events = [];
  List<Map<String, String>> friendEvents = [];
  final Set<String> interestedIn = <String>{};
  // user location (***fixed for now – West Lafayette***)
  final double userLat = 40.424757517118486;
  final double userLon = -86.91059763903115;
  // radius filter (default 5000m = 5km)
  double radiusMeters = 5000;
  double maxPrice = 1000;
  bool isLoading = true;
  List<Widget> contactsToAdd = [];
  bool contactsAdded = false;
  List<Contact> contactList = [];

  Future<void> fetchFriendEvents() async {
    //TODO: check that function is correct and logic actually works.
    try {
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
      final response = await api.friendsGet();
      if (response.data != null) {
        setState(() {
          friendEvents = response.data!.map<Map<String, String>>((e) {
            final dateTime = e.dateTime.toLocal();
            final formattedDate =
                "${dateTime.month}/${dateTime.day}/${dateTime.year}";

            // convert distanceMeters → readable text

            return {
              "id": e.eventId!,
              "name": e.name,
              "date": formattedDate,
              "description": e.description,
              "ticketsLeft": e.internalTicketCount.toString(),
            };
          }).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching friend events: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchEvents({
    String? startDate,
    String? endDate,
    double? lat,
    double? lon,
    double? radius,
    double? maxPrice,
  }) async {
    try {
      //faulty
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();

      final response = await api.rootGet(
        startDate: DateTime.tryParse(startDate ?? ""),
        endDate: DateTime.tryParse(endDate ?? ""),
        lat: lat ?? userLat,
        lon: lon ?? userLon,
        radiusMeters: (radius ?? radiusMeters).toInt(),
        //maxPrice: maxPrice ?? this.maxPrice, // TODO: add maxPrice filter
      );
      maxPrice = 1000;
      if (response.data == null) {
        print("Failed to load events: response is null");
        setState(() => isLoading = false);
        return;
      } else {
        setState(() {
          events = response.data!.map<Map<String, String>>((e) {
            final dateTime = e.dateTime.toLocal();
            final formattedDate =
                "${dateTime.month}/${dateTime.day}/${dateTime.year}";

            // convert distanceMeters → readable text
            double? distanceMeters = radius ?? radiusMeters;
            String distanceDisplay = "N/A";
            if (distanceMeters < 1000) {
              distanceDisplay = "${distanceMeters.toStringAsFixed(0)} m";
            } else {
              distanceDisplay =
                  "${(distanceMeters / 1000).toStringAsFixed(2)} km";
            }

            return {
              "id": e.eventId!,
              "name": e.name,
              "date": formattedDate,
              "description": e.description,
              "ticketsLeft": e.internalTicketCount.toString(),
              "distance": distanceDisplay,
            };
          }).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching events: $e");
      isLoading = false;
    }
  }

  Widget buildEventCard(Map<String, String> event) {
    bool isInterested = interestedIn.contains(event["id"]);
    return InkWell(
      onTap: () => (),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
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
                      event["name"] ?? "Event Name Missing",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => {
                      event["id"] == null
                          ? _toggleInterested(event["id"]!)
                          : null,
                    },
                    icon: Icon(
                      isInterested ? Icons.star : Icons.star_border,
                      color: isInterested
                          ? Colors.yellow.shade700
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16),
                  const SizedBox(width: 4),
                  Text(event["date"] ?? "Date TBD"),
                  const SizedBox(width: 16),
                  const Icon(Icons.location_on, size: 16),
                  const SizedBox(width: 4),
                  Text(event["distance"] ?? "Location TBD"),
                ],
              ),
              const SizedBox(height: 8),
              Text(event["description"] ?? "No details."),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
  Future<void> fetchContacts(BuildContext context) async {
    if (!await FlutterContacts.requestPermission()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Permission not granted"),
        ),
      );
      return;
    }
    final contacts = await FlutterContacts.getContacts();
    if (mounted) {
      setState(() {
        contactList = contacts;
      });
    }
    developer.log(contactList.toString());
  }

  Future<void> loadContacts() async {
    if (contactList.isEmpty) {
      return;
    }
    
    // Wait for authentication with a timeout instead of blocking loop
    int retries = 0;
    while ((authToken == null || authToken!.isEmpty) && retries < 5) {
      await Future.delayed(Duration(milliseconds: 200));
      retries++;
    }
    if (authToken == null || authToken!.isEmpty) {
      developer.log("Cannot load contacts: User not authenticated after retries");
      return;
    }
    List<Widget> contacts = [];
    final api = ApiHandler.instance!.ContactsApiHandle.getDefaultApi();
    final apiSocial = ApiHandler.instance!.SocialApiHandle.getDefaultApi();
    final phoneNumbers = contactList
        .where((contact) => contact.phones.isNotEmpty)
        .map((contact) => contact.phones.first.number)
        .toList();
    
    if (phoneNumbers.isEmpty) {
      return;
    }
    
    try {
      final fetchedContacts = await api.contactsGetUsersByPhoneNumbersPost(
        userContactsRequest: UserContactsRequest((b) => b..phoneNumbers.replace(phoneNumbers)),
      );
      
      if (fetchedContacts.data != null) {
        for (var contact in fetchedContacts.data!) {
          contacts.add(
            Row(
              children: [
                Text((contact.firstName ?? "") + " " + (contact.lastName ?? "")),
                IconButton(
                  onPressed: () async {
                    try {
                      await apiSocial.meFriendsPost(
                        friendRequest: FriendRequest((b) => b..email = contact.username!),
                      );
                    } catch (e) {
                      developer.log("Error sending friend request: $e");
                    }
                  },
                  icon: Icon(Icons.add),
                ),
              ],
            ),
          );
        }
      }
      
      // Update state and show dialog after current frame
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !contactsAdded && contacts.isNotEmpty) {
            setState(() {
              contactsToAdd = contacts;
              contactsAdded = true;
            });
            showDialog(
              context: context,
              builder: (context) => Dialog(
                child: Column(
                  children: contacts,
                ),
              ),
            );
          }
        });
      }
    } catch (e) {
      developer.log("Error loading contacts: $e");
      // Don't show error to user if it's just a timing issue
    }
  }

  @override
  Widget build(BuildContext context) {
    // Note: Dialog is now shown from loadContacts() to avoid build phase issues
    return Scaffold(
      appBar: AppBar(
        title: Text("Where to next?"),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_outlined),
            tooltip: 'Filter',
            onPressed: () {
              _showFilterPopup(context);
            },
          ),
          IconButton(
            onPressed: () => showSlidingBox(
              context: context,
              box: SlidingBox(
                body: Column(
                  children: [SettingsSliderBox(), FriendSettingsWidget()],
                ),
              ),
            ),
            icon: Variables.profilePicture,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          //TODO: check this as well.
          Text("Care to join your friends?", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          SizedBox(
            height: 200,
            child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : friendEvents.isEmpty
              ? const Center(child: Text("No friend events found."))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: friendEvents.length,
                  itemBuilder: (context, index) {
                    final friendEvent = friendEvents[index];
                    return SizedBox(
                      width: 300,
                      child: buildEventCard(friendEvent),
                    );
                  },
                ),
          ),
          const SizedBox(height: 16),
          Text("Discover events:", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Expanded(
            child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : events.isEmpty
                  ? const Center(child: Text("No events found."))
                  : ListView.builder(
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        final event = events[index];
                        return buildEventCard(event);
                      },
                    ),
          ),
        ],)
      ),
    );
  }

  void _showFilterPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: const Text('Filter Events'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('By Date Range'),
                    leading: const Icon(Icons.date_range),
                    onTap: () {
                      Navigator.pop(context);
                      _showDateRangePicker(context);
                    },
                  ),
                  ListTile(
                    title: const Text('Alphabetical Order'),
                    leading: const Icon(Icons.sort_by_alpha),
                    onTap: () {
                      Navigator.pop(context);
                      _showAlphabeticalOptions(context);
                    },
                  ),
                  const Divider(),
                  const Text(
                    "Filter by Radius",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    value: radiusMeters,
                    min: 1000,
                    max: 200000,
                    divisions: 199,
                    label:
                        '${(radiusMeters / 1000).toStringAsFixed(1)} km radius',
                    onChanged: (value) {
                      setStateDialog(() {
                        radiusMeters = value;
                      });
                    },
                  ),
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      setState(() => isLoading = true);
                      await fetchEvents(radius: radiusMeters);
                    },
                    child: const Text("Apply Radius Filter"),
                  ),
                  Slider(
                    value: maxPrice,
                    min: 0,
                    max: 1000,
                    divisions: 1000,
                    label: 'Max Price: \$${maxPrice.toStringAsFixed(2)}',
                    onChanged: (value) {
                      setStateDialog(() {
                        maxPrice = value;
                      });
                    },
                  ),
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      await fetchEvents(maxPrice: maxPrice);
                    },
                    child: const Text("Apply Price Filter"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // placeholder for date range picker *** will be refined ***
  // user picks a data range. convert to ISO string format. call fetchevent. setstate() triggers a rebuild.
  void _showDateRangePicker(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024, 1),
      lastDate: DateTime(2026, 12),
    );

    if (picked != null) {
      // convert to ISO-8601 strings
      final String startIso = picked.start.toIso8601String();
      final String endIso = picked.end.toIso8601String();

      // re-fetch data from backend with date range applied
      setState(() {
        isLoading = true;
      });
      await fetchEvents(startDate: startIso, endDate: endIso);
    }
  }

  // placeholder for alphabetical options *** will be refined ***
  // sorting is instant (does not need API call) --> setState() to trigger rebuild
  void _showAlphabeticalOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: const Text('Sort Alphabetically'),
          children: [
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context);

                setState(() {
                  events.sort(
                    (a, b) => a["name"]!.toLowerCase().compareTo(
                      b["name"]!.toLowerCase(),
                    ),
                  );
                });

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Sorted: A → Z')));
              },
              child: const Text('A → Z'),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context);

                setState(() {
                  events.sort(
                    (a, b) => b["name"]!.toLowerCase().compareTo(
                      a["name"]!.toLowerCase(),
                    ),
                  );
                });

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Sorted: Z → A')));
              },
              child: const Text('Z → A'),
            ),
          ],
        );
      },
    );
  }

  void _toggleInterested(String event) {
    final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
    api.interestedPost(body: event);
    setState(() {
      if (interestedIn.contains(event)) {
        interestedIn.remove(event);
      } else {
        interestedIn.add(event);
      }
    });
  }
}
