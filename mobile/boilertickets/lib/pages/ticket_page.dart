import 'package:events_api/events_api.dart';
import "package:boilertickets/api_handler.dart";
import "package:boilertickets/pages/friend_settings_widget.dart";
import "package:boilertickets/pages/settings_slider_box.dart";
import "package:flutter/material.dart";
import "package:flutter_sliding_box/flutter_sliding_box.dart";
import "package:boilertickets/variables.dart";
import 'package:boilertickets/ui_variables.dart';
import 'package:built_collection/built_collection.dart';

// Typedefs must be declared at the top-level.
typedef EventData = Map<String, String>;

class TicketPage extends StatefulWidget {
  const TicketPage({super.key});

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_onFocusChange);
    fetchEvents();
    _fetchSearchHistory(); // Load saved and unsaved searches on init
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_onFocusChange);
    _searchFocusNode.dispose();
    searchController.dispose();
    super.dispose();
  }

  // --- State and Variables ---

  List<EventData> events = [];
  final Set<String> interestedIn = <String>{};
  final double userLat = 40.424757517118486;
  final double userLon = -86.91059763903115;
  double radiusMeters = 5000;

  bool isLoading = true;

  final TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  List<EventSearchDTO> recentSavedSearches = [];
  List<EventSearchDTO> recentUnsavedSearches = [];
  List<EventSearchDTO> sessionSearches = []; // Track searches made this session

  bool _isSearchFocused = false;
  final FocusNode _searchFocusNode = FocusNode();

  List<String> get _recentSearches {
    // Show saved searches + current session's unsaved searches only
    final all = [
      ...recentSavedSearches.map((e) => e.searchQuery ?? ""),
      ...sessionSearches.map((e) => e.searchQuery ?? ""),
    ];
    return all.where((s) => s.isNotEmpty).toList();
  }

  bool _isSearchSaved(String query) {
    return recentSavedSearches.any((e) => e.searchQuery == query);
  }

  EventSearchDTO? _findSearchByQuery(String query) {
    // Try saved first
    final saved = recentSavedSearches.where((e) => e.searchQuery == query);
    if (saved.isNotEmpty) return saved.first;

    // Then session searches
    final session = sessionSearches.where((e) => e.searchQuery == query);
    if (session.isNotEmpty) return session.first;

    // Finally check unsaved from backend (for save/unsave operations)
    final unsaved = recentUnsavedSearches.where((e) => e.searchQuery == query);
    if (unsaved.isNotEmpty) return unsaved.first;

    return null;
  }

  void _onFocusChange() {
    setState(() {
      _isSearchFocused = _searchFocusNode.hasFocus;
    });
  }

  void _submitSearch(String query) async {
    if (query.trim().isNotEmpty) {
      setState(() {
        searchQuery = query.toLowerCase();
      });
      _searchFocusNode.unfocus();
      await fetchEvents();
      // Add a small delay to ensure backend has processed the search
      await Future.delayed(const Duration(milliseconds: 500));
      await _fetchSearchHistory(); // Refresh API-backed recent searches
      print("Search history fetched. Unsaved: ${recentUnsavedSearches.length}, Saved: ${recentSavedSearches.length}");
    }
  }

  Future<void> _saveSearch(EventSearchDTO search) async {
    try {
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
      await api.searchesSavedPost(
        eventSearchSaveDTO: EventSearchSaveDTO(
          (b) => b..createdAt = search.createdAt,
        ),
      );

      // Await the fetch history to ensure the local lists are updated from the API
      await _fetchSearchHistory();

      // Now update the local UI state after API data is refreshed
      setState(() {
        // Remove from session searches since it's now saved and pulled from API
        sessionSearches.removeWhere((s) => s.searchQuery == search.searchQuery);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Search saved!')),
      );
    } catch (e) {
      print("Error saving search: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save search')),
      );
    }
  }

  Future<void> _unsaveSearch(EventSearchDTO search) async {
    try {
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
      await api.searchesSavedDelete(
        eventSearchSaveDTO: EventSearchSaveDTO(
          (b) => b..createdAt = search.createdAt,
        ),
      );
      await _fetchSearchHistory(); // Refresh the lists
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Search unsaved')),
      );
    } catch (e) {
      print("Error unsaving search: $e");
    }
  }

  Future<void> fetchEvents({
    String? startDate,
    String? endDate,
    double? lat,
    double? lon,
    double? radius,
  }) async {
    setState(() => isLoading = true);
    try {
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
      print("Fetching events with query: '$searchQuery'");

      // Note: You may need to configure timeout in your ApiHandler initialization
      // For now, let's just add a try-catch to handle the timeout gracefully

      final response = await api.rootGet(
        startDate: DateTime.tryParse(startDate ?? ""),
        endDate: DateTime.tryParse(endDate ?? ""),
        lat: lat ?? userLat,
        lon: lon ?? userLon,
        radiusMeters: (radius ?? radiusMeters).toInt(),
        name: searchQuery.isNotEmpty ? searchQuery : null,
      );

      if (response.data == null) {
        print("Failed to load events: response is null");
        setState(() => isLoading = false);
        return;
      } else {
        setState(() {
          events = response.data!.map<EventData>((e) {
            final dateTime = e.dateTime.toLocal();
            final formattedDate =
                "${dateTime.month}/${dateTime.day}/${dateTime.year}";
            double distanceMetersValue = radius ?? radiusMeters;
            String distanceDisplay = distanceMetersValue < 1000
                ? "${distanceMetersValue.toStringAsFixed(0)} m"
                : "${(distanceMetersValue / 1000).toStringAsFixed(2)} km";

            return {
              "id": e.eventId!,
              "name": e.name,
              "date": formattedDate,
              "description": e.description,
              "ticketsLeft": e.internalTicketCount.toString(),
              "distance": distanceDisplay,
              "location": (e.location.latitude != null &&
                      e.location.longitude != null)
                  ? "${e.location.latitude!.toStringAsFixed(4)}, ${e.location.longitude!.toStringAsFixed(4)}"
                  : "Coordinates N/A",
              "price": "",
              "createdBy": "External Host",
              "isUserAttending": "false",
            };
          }).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching events: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchSearchHistory() async {
    try {
      print("Fetching search history...");
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
      final response = await api.searchesGet();

      // response.data is the SearchesGet200Response object
      final searches = response.data;
      print("Received search history response");
      print("Saved searches: ${searches?.recentSavedSearches?.length ?? 0}");
      print("Unsaved searches: ${searches?.recentUnsavedSearches?.length ?? 0}");

      if (searches?.recentUnsavedSearches != null) {
        for (var search in searches!.recentUnsavedSearches!) {
          print("Unsaved: '${search.searchQuery}' at ${search.createdAt}");
        }
      }

      setState(() {
        recentSavedSearches =
            (searches?.recentSavedSearches ?? BuiltList<EventSearchDTO>()).toList();
        recentUnsavedSearches =
            (searches?.recentUnsavedSearches ?? BuiltList<EventSearchDTO>()).toList();
      });
    } catch (e) {
      print("Error fetching search history: $e");
    }
  }

  void _toggleInterested(String eventId) {
    final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
    api.interestedPost(body: eventId);
    setState(() {
      if (interestedIn.contains(eventId)) {
        interestedIn.remove(eventId);
      } else {
        interestedIn.add(eventId);
      }
    });
  }



  void _setReminder(EventData event) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Reminder set for ${event["name"] ?? 'this event'}!",
        ),
      ),
    );
  }

  void _showEventDetails(EventData event) {
    final bool isUserAttending = event["isUserAttending"] == "true";

    String actionButtonText = "Get Tickets";
    IconData actionButtonIcon = Icons.shopping_cart;
    String snackBarMessage =
        "Redirecting to ticket portal for ${event["name"] ?? 'this event'}...";

    if (isUserAttending) {
      actionButtonText = "My Tickets";
      actionButtonIcon = Icons.check_circle;
      snackBarMessage =
          "Displaying your ticket for ${event["name"] ?? 'this event'}...";
    }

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
                      event["name"] ?? "A Gathering",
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
                          event["date"] ?? "Date Unknown",
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 20),
                        const Icon(Icons.location_on, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          event["location"] ?? "Location Not Set",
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
                      event["description"] ?? "No detailed description provided.",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    if (event["price"]?.isNotEmpty ?? false) ...[
                      const Text(
                        "Ticket Price:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "\$${event["price"]}",
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                    ],

                    const Divider(),
                    const SizedBox(height: 10),
                    Text(
                      "Hosted by: ${event["createdBy"] ?? "Anonymous"}",
                    ),
                    const SizedBox(height: 8),

                    Text("Tickets Left: ${event["ticketsLeft"] ?? 'TBD'}"),

                    const SizedBox(height: 30),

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
                              style: TextStyle(fontSize: 18),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              backgroundColor: Colors.orange,
                            ),
                          ),
                        ),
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

  Widget buildEventCard(EventData event) {
    bool isInterested = interestedIn.contains(event["id"]);
    return InkWell(
      onTap: () => _showEventDetails(event),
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
                    onPressed: () {
                      if (event["id"] != null) {
                        _toggleInterested(event["id"]!);
                      }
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
              Text(
                event["description"] ?? "No details.",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text("Tickets Left: ${event["ticketsLeft"] ?? 'TBD'}"),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widget Build Methods (Main UI) ---

  @override
  Widget build(BuildContext context) {
    final filteredEvents = events
        .where((event) =>
            event["name"]!.toLowerCase().contains(searchQuery) ||
            event["description"]!.toLowerCase().contains(searchQuery))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Where to next?"),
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
      body: GestureDetector(
        onTap: () {
          _searchFocusNode.unfocus();
          setState(() {
            _isSearchFocused = false;
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Column(
                children: [
                  TextField(
                    controller: searchController,
                    focusNode: _searchFocusNode,
                    decoration: InputDecoration(
                      hintText: "Search events...",
                      prefixIcon: IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () => _submitSearch(searchController.text),
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.bookmark_border),
                        onPressed: () async {
                          // Get the current text from the controller
                          final currentQuery = searchController.text.trim();

                          if (currentQuery.isNotEmpty) {
                            final query = currentQuery.toLowerCase();

                            // 1. Check if the query already exists (saved or in session/recent unsaved)
                            final existingSearch = _findSearchByQuery(query);

                            if (existingSearch != null) {
                              // If it exists and is already saved, notify the user.
                              if (_isSearchSaved(query)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Search already saved!')),
                                );
                              } else {
                                // If it exists but is unsaved (either recent API unsaved or session unsaved), save it.
                                await _saveSearch(existingSearch);
                              }
                            } else {
                              // 2. If it is a completely NEW query (not submitted or saved yet), create a DTO and save it directly.
                              final newSearch = EventSearchDTO(
                                (b) => b
                                  ..searchQuery = currentQuery
                                  ..createdAt = DateTime.now().toUtc(),
                              );

                              // _saveSearch will save the search and refresh the lists from the backend inside its function.
                              await _saveSearch(newSearch);
                            }
                          } else {
                            // Empty search query
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Enter a search query to save.')),
                            );
                          }
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: _submitSearch,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.toLowerCase();
                      });
                    },
                    onTap: () {
                      setState(() {
                        _isSearchFocused = true;
                      });
                    },
                  ),
                  if (_isSearchFocused && _recentSearches.isNotEmpty)
                    Card(
                      margin: const EdgeInsets.only(top: 2.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10.0, 8.0, 10.0, 4.0),
                            child: Text(
                              "Recent Searches",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                          ListView.builder(
                            shrinkWrap: true,
                            itemCount: _recentSearches.length,
                            itemBuilder: (context, index) {
                              final query = _recentSearches[index];
                              return ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                leading: const Icon(Icons.history, size: 18),
                                title: Text(
                                  query,
                                  style: const TextStyle(fontSize: 16)
                                ),
                                onTap: () {
                                  setState(() {
                                    searchController.text = query;
                                    searchQuery = query.toLowerCase();
                                    _isSearchFocused = false;
                                    _searchFocusNode.unfocus();
                                  });
                                },
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Show save/unsave icon based on whether it's saved
                                    IconButton(
                                      icon: Icon(
                                        _isSearchSaved(query) ? Icons.bookmark : Icons.bookmark_border,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        final search = _findSearchByQuery(query);
                                        if (search != null) {
                                          if (_isSearchSaved(query)) {
                                            _unsaveSearch(search);
                                          } else {
                                            _saveSearch(search);
                                          }
                                        }
                                      },
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                    // The Icons.clear button has been removed from here
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredEvents.isEmpty
                          ? Center(child: Text(searchQuery.isEmpty ? "No events found." : "No events match \"${searchController.text}\"."))
                          : ListView.builder(
                              itemCount: filteredEvents.length,
                              itemBuilder: (context, index) {
                                final event = filteredEvents[index];
                                return buildEventCard(event);
                              },
                            ),
              ),
            ],
          ),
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
                    (a, b) => (a)["name"]!.toLowerCase().compareTo(
                      (b)["name"]!.toLowerCase(),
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
                    (a, b) => (b)["name"]!.toLowerCase().compareTo(
                      (a)["name"]!.toLowerCase(),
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