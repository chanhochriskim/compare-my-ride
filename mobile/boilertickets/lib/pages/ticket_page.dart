import "package:boilertickets/api_handler.dart";
import "package:boilertickets/pages/friend_settings_widget.dart";
import "package:boilertickets/pages/settings_slider_box.dart";
import "package:flutter/material.dart";
import "package:flutter_sliding_box/flutter_sliding_box.dart";
import "package:boilertickets/variables.dart";
import 'package:boilertickets/ui_variables.dart';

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
  }

  List<Map<String, String>> events = [];
  final Set<String> interestedIn = <String>{};
  final double userLat = 40.424757517118486;
  final double userLon = -86.91059763903115;
  double radiusMeters = 5000;

  bool isLoading = true;

  final TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  Future<void> fetchEvents({
    String? startDate,
    String? endDate,
    double? lat,
    double? lon,
    double? radius,
  }) async {
    try {
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
      final response = await api.rootGet(
        startDate: DateTime.tryParse(startDate ?? ""),
        endDate: DateTime.tryParse(endDate ?? ""),
        lat: lat ?? userLat,
        lon: lon ?? userLon,
        radiusMeters: (radius ?? radiusMeters).toInt(),
      );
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

  @override
  Widget build(BuildContext context) {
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
        child: Column(
          children: [
            // Search bar
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search events...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : events.isEmpty
                      ? const Center(child: Text("No events found."))
                      : ListView.builder(
                          itemCount: events
                              .where((event) =>
                                  event["name"]!
                                      .toLowerCase()
                                      .contains(searchQuery) ||
                                  event["description"]!
                                      .toLowerCase()
                                      .contains(searchQuery))
                              .length,
                          itemBuilder: (context, index) {
                            final filtered = events
                                .where((event) =>
                                    event["name"]!
                                        .toLowerCase()
                                        .contains(searchQuery) ||
                                    event["description"]!
                                        .toLowerCase()
                                        .contains(searchQuery))
                                .toList();
                            final event = filtered[index];
                            return buildEventCard(event);
                          },
                        ),
            ),
          ],
        ),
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
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDateRangePicker(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024, 1),
      lastDate: DateTime(2026, 12),
    );

    if (picked != null) {
      final String startIso = picked.start.toIso8601String();
      final String endIso = picked.end.toIso8601String();

      setState(() {
        isLoading = true;
      });
      await fetchEvents(startDate: startIso, endDate: endIso);
    }
  }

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
