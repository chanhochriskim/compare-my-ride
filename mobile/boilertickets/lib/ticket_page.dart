import "package:boilertickets/api/default_api.dart";
import "package:boilertickets/auth/http_bearer_auth.dart";
import "package:flutter/material.dart";
import "package:flutter_sliding_box/flutter_sliding_box.dart";
import "package:boilertickets/variables.dart";
import "package:boilertickets/settings_slider_box.dart";
import "package:boilertickets/friend_settings_widget.dart";
import 'package:boilertickets/api.dart';
import 'package:boilertickets/ui_variables.dart';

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
  }

  // dummy events data (pulling from events.py API)
  List<Map<String, String>> events = [];

  // user location (***fixed for now – West Lafayette***)
  final double userLat = 40.424757517118486;
  final double userLon = -86.91059763903115;
  // radius filter (default 5000m = 5km)
  double radiusMeters = 5000;

  bool isLoading = true;

  Future<void> fetchEvents({
    String? startDate,
    String? endDate,
    double? lat,
    double? lon,
    double? radius,
  }) async {
    try {
      final api = DefaultApi();
      String token = api.apiClient.authentication is HttpBearerAuth
          ? (api.apiClient.authentication as HttpBearerAuth).accessToken ?? ""
          : "";
      print("Fetching events with authToken=$token");
      final response = await api.rootGet(
        startDate: DateTime.tryParse(startDate ?? ""),
        endDate: DateTime.tryParse(endDate ?? ""),
        lat: lat ?? userLat,
        lon: lon ?? userLon,
        radiusMeters: (radius ?? radiusMeters).toInt(),
      );
      if (response == null) {
        print("Failed to load events: response is null");
        setState(() => isLoading = false);
        return;
      } else {
        setState(() {
          events = response.map<Map<String, String>>((e) {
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
              "name": e.name,
              "date": formattedDate,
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

  @override
  Widget build(BuildContext context) {
    // Please note that sliding box doesnt correctly work with hot reloads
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
                  children: [
                    SettingsSliderBox(),
                    FriendSettingsWidget(),
                  ],
                ),
              ),
            ),
            icon: Variables.profilePicture,
          ),
        ],
      ),
      body: Row(
        children: [
          Padding(  
            padding: const EdgeInsets.all(16.0),
            child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : events.isEmpty
            ? const Center(child: Text("No events found."))
            : ListView.builder(
                itemCount: events.length,
                itemBuilder: (context, index) {
                  final event = events[index];
                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      title: Text(
                        event["name"]!,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event["date"]!,
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "> ${event["distance"]} away",
                            style: const TextStyle(color: Colors.blueGrey),
                          ),
                        ],
                      ),
                      leading: const Icon(
                        Icons.event,
                        color: Colors.deepPurple,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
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
}
