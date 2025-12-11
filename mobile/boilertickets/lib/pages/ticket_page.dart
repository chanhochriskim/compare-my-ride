import "dart:math";

import "package:boilertickets/api_handler.dart";
import "package:boilertickets/pages/all_chats_page.dart";
import "package:boilertickets/pages/chat_page.dart";
import "package:boilertickets/pages/event_page.dart";
import "package:boilertickets/pages/events_page.dart";
import 'package:boilertickets/pages/qna_page.dart';
import "package:boilertickets/pages/friend_settings_widget.dart";
import "package:boilertickets/pages/settings_slider_box.dart";
import 'package:url_launcher/url_launcher.dart';
import "package:boilertickets/pages/event_details_page.dart";
import "package:events_api/events_api.dart";
import "package:flutter/material.dart";
import "package:flutter_sliding_box/flutter_sliding_box.dart";
import "package:boilertickets/variables.dart";
import 'package:boilertickets/ui_variables.dart';
import 'package:built_collection/built_collection.dart';
import 'package:intl/intl.dart';

import "package:social_api/social_api.dart";
import "package:contacts_api/contacts_api.dart";
import "package:flutter_contacts/flutter_contacts.dart";
import "dart:developer" as developer;
import "package:fl_chart/fl_chart.dart";
import "package:share_plus/share_plus.dart";

typedef EventData = Map<String, String>;
// for making HTTP requests & decoding JSON

class EditEventScreen extends StatefulWidget {
  final EventData event;
  final Function onEventUpdated;

  const EditEventScreen({
    super.key,
    required this.event,
    required this.onEventUpdated,
  });

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final api =ApiHandler.instance!.SocialApiHandle.getDefaultApi();
    api.meGet().then((response) {
      setState(() {
        Variables.userId = response.data!.id!.toString();
      });
    });
    _nameController = TextEditingController(text: widget.event["name"]);
    _descriptionController = TextEditingController(text: widget.event["description"]);

    final locationParts = (widget.event["location"] ?? "0.0, 0.0").split(", ");
    _latitudeController = TextEditingController(text: locationParts[0]);
    _longitudeController = TextEditingController(text: locationParts.length > 1 ? locationParts[1] : "0.0");

  final fullDateTimeString = widget.event["fullDateTimeIso"];
  DateTime initialDateTime;

  if (fullDateTimeString != null) {
    initialDateTime = DateTime.parse(fullDateTimeString);
  } else {
    final dateParts = (widget.event["date"] ?? "1/1/2025").split("/");
    initialDateTime = DateTime(
      int.parse(dateParts[2]),
      int.parse(dateParts[0]),
      int.parse(dateParts[1]),
      18, 
    );
    }
  _selectedDate = initialDateTime;
  _selectedTime = TimeOfDay.fromDateTime(initialDateTime);
}

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime(2026, 12),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _submitUpdate() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSubmitting = true);

      try {
        final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();

        final eventDateTime = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          _selectedTime.hour,
          _selectedTime.minute,
        );

        final lat = double.tryParse(_latitudeController.text.trim());
        final lon = double.tryParse(_longitudeController.text.trim());

        if (lat == null || lon == null) {
          throw Exception('Invalid latitude or longitude');
        }

        final eventCreate = EventCreate(
          (b) => b
            ..name = _nameController.text.trim()
            ..description = _descriptionController.text.trim()
            ..dateTime = eventDateTime.toUtc()
            ..location = Location(
              (l) => l
                ..latitude = lat
                ..longitude = lon,
            ).toBuilder()
            ..private = false,
        );

        await api.eventIdPatch(
          eventId: widget.event["id"]!,
          eventCreate: eventCreate,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Event updated successfully!')),
          );
          Navigator.pop(context);
          widget.onEventUpdated();
        }
      } catch (e) {
        print("Error updating event: $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update event: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isSubmitting = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Edit ${widget.event["name"]}')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Event Name *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.event),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an event name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectDate(context),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            "${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}",
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectTime(context),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Time',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.access_time),
                          ),
                          child: Text(
                            _selectedTime.format(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _latitudeController,
                        decoration: const InputDecoration(
                          labelText: 'Latitude *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_on),
                        ),
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Required';
                          }
                          if (double.tryParse(value.trim()) == null) {
                            return 'Invalid';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _longitudeController,
                        decoration: const InputDecoration(
                          labelText: 'Longitude *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_on),
                        ),
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Required';
                          }
                          if (double.tryParse(value.trim()) == null) {
                            return 'Invalid';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitUpdate,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Save Changes',
                            style: TextStyle(fontSize: 18),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TicketPage extends StatefulWidget {
  const TicketPage({super.key});

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  // ----- Comments state -----
  final TextEditingController _commentController = TextEditingController();
  List<CommentDTO> _currentComments = [];
  String? _currentCommentsEventId;
  bool _isLoadingComments = false;
  bool _isSubmittingComment = false;
  String? loggedInUsername;

  @override
  void initState() {
    super.initState();
    _loadLoggedInUser();

    fetchEvents();
    fetchRecommendedEvents();
    _fetchSearchHistory();
    fetchContacts(context);
    // Defer loadContacts to avoid calling during build phase
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadContacts();
    });
  }

  Future<void> _loadLoggedInUser() async {
    try {
      final api = ApiHandler.instance!.SocialApiHandle.getDefaultApi();
      final response = await api.meGet();

      setState(() {
        loggedInUsername = response.data?.username ?? "Anonymous";
      });

      print("Loaded logged-in username: $loggedInUsername");
    } catch (e) {
      print("Error fetching logged-in username: $e");
      setState(() {
        loggedInUsername = "Anonymous";
      });
    }
  }

  // dummy events data (pulling from events.py API)
  List<Map<String, String>> events = [];
  List<Map<String, String>> recommendedEvents = [];
  List<Map<String, String>> friendEvents = [];
  @override
  void dispose() {
    _searchFocusNode.removeListener(_onFocusChange); 
    _searchFocusNode.dispose();
    searchController.dispose();
    minPriceController.dispose();
    maxPriceTextController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  // List<EventData> events = [];
  final Set<String> interestedIn = <String>{};
  // user location (***fixed for now – West Lafayette***)
  // final double userLat = 40.424757517118486;
  // final double userLon = -86.91059763903115;
  final double userLat = 40.43;
  final double userLon = -86.92;
  // radius filter (default 5000m = 5km)
  double radiusMeters = 5000;
  double maxPrice = 1000;
  bool isLoading = true;
  List<Widget> contactsToAdd = [];
  bool contactsAdded = false;
  List<Contact> contactList = [];
  bool isRecommended = true;

Future<void> _trackInteraction(String eventId) async {
  try {
    final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
    await api.eventIdPopularityPost(eventId: eventId);
    
    print("Successfully tracked popularity increment for event $eventId ");

  } catch (e) {
    print("Error tracking interaction: $e");
  }
}

  Future<void> _loadCommentsForEvent(String eventId) async {
    setState(() {
      _isLoadingComments = true;
      _currentCommentsEventId = eventId;
      _currentComments = [];
    });

    try {
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
      final response = await api.eventIdCommentsGet(eventId: eventId);

      final BuiltList<CommentDTO>? built = response.data;

      print("RAW backend: ${response.data ?? 'NULL'}");
      // if (response.data != null) {
      //   print("Type = ${response.data.runtimeType}");
      // }

      if (built != null) {
        setState(() {
          _currentComments = built.toList();
          _isLoadingComments = false;
        });
      } else {
        print(
          "Deserializer returned NULL. Raw data probably not a JSON array.",
        );
        setState(() {
          _currentComments = [];
          _isLoadingComments = false;
        });
      }
    } catch (e, st) {
      print("Error loading comments for $eventId: $e");
      print(st);
      setState(() {
        _isLoadingComments = false;
        _currentComments = [];
      });
    }
  }

  Future<void> _submitCommentForEvent(String eventId) async {
    final rawText = _commentController.text.trim();
    if (rawText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a comment first.')),
      );
      return;
    }

    setState(() {
      _isSubmittingComment = true;
    });

    try {
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();

      final commentCreate = CommentCreate((b) => b..content = rawText);

      final response = await api.eventIdCommentsPost(
        eventId: eventId,
        commentCreate: commentCreate,
      );
      final created = response.data;
      if (created != null) {
        // Patch in the logged-in username
        final patched = created.rebuild((b) => b..username = loggedInUsername);

        setState(() {
          _currentComments.insert(0, patched);
          if (modalSetState != null) {
            modalSetState!(() {
              modalComments.insert(0, patched);
            });
          }
        });
      }

      _commentController.clear();
    } catch (e) {
      print("Error submitting comment for event $eventId: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to post comment.')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingComment = false;
        });
      }
    }
  }

  Future<void> fetchRecommendedEvents() async {
    try {
      final api = ApiHandler.instance!.RecommendationsApiHandle.getDefaultApi();
      
      final response = await api.recommendationsLocationGet(
        userLat: userLon,
        userLon: userLat,
      );
      print("recommendations");
      print(response.data?.toString());
      print(response.statusCode);
      setState(() {
        recommendedEvents = response.data!.map<Map<String, String>>((e) {
          return {
            "id": e.eventId!,
            "name": e.name,
            "date": e.dateTime.toLocal().toString(),
            "description": e.description,
          };
        }).toList();
      });
    } catch (e) {
      print("Error fetching recommended events: $e");
      setState(() {
        recommendedEvents.add(
          Map<String, String>.from({
            "id": "recommended",
            "name": "failure",
            "date": DateTime.now().toIso8601String(),
            "description": "failure to fetch recommended events",
            "ticketsLeft": "0",
          }),
        );
      });
    }
  }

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

  // Filter controllers (sprint 3, story 2)
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceTextController = TextEditingController();

  final _nameController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);

  final TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  List<EventSearchDTO> recentSavedSearches = [];
  List<EventSearchDTO> recentUnsavedSearches = [];

  bool _isSearchFocused = false;
  bool _hasSearchedInSession = false;
  final FocusNode _searchFocusNode = FocusNode();

  List<String> get _recentSearches {
    // 1. Collect all saved queries
    final savedQueries = recentSavedSearches
        .map((e) => e.searchQuery ?? "")
        .where((s) => s.isNotEmpty)
        .map((s) => s.trim())
        .toList();

    // 2. Collect unsaved queries, only if a search has been done this session,
    //    and apply a strict limit of 2 (assuming the list is chronologically ordered from the server).
    final unsavedQueriesLimited = _hasSearchedInSession
        ? recentUnsavedSearches
              .where((e) => e.searchQuery != null && e.searchQuery!.isNotEmpty)
              .map((e) => e.searchQuery!.trim())
              .take(2)
        : const Iterable<String>.empty();

    // 3. Combine both lists
    final combinedQueries = [...savedQueries, ...unsavedQueriesLimited];

    // 4. Remove duplicates and limit the total display to 5
    return combinedQueries.toSet().toList().take(5).toList();
  }

  bool _isSearchSaved(String query) {
    return recentSavedSearches.any(
      (e) => e.searchQuery?.toLowerCase() == query.toLowerCase(),
    );
  }

  EventSearchDTO? _findSearchByQuery(String query) {
    final lowerCaseQuery = query.toLowerCase();

    // Find in saved list
    final saved = recentSavedSearches.where(
      (e) => e.searchQuery?.toLowerCase() == lowerCaseQuery,
    );
    if (saved.isNotEmpty) return saved.first;

    // Find in unsaved list (newly logged searches from server will be here)
    final unsaved = recentUnsavedSearches.where(
      (e) => e.searchQuery?.toLowerCase() == lowerCaseQuery,
    );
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
      final currentQuery = query.trim();
      final lowerCaseQuery = currentQuery.toLowerCase();

      _searchFocusNode.unfocus();

      setState(() {
        searchQuery = lowerCaseQuery;
        _hasSearchedInSession = true;
      });

      // 1. Perform search (logs it on server with server's timestamp)
      await fetchEvents();

      // 2. Fetch history (get the accurate server timestamp for the search we just ran)
      await Future.delayed(const Duration(milliseconds: 500));
      await _fetchSearchHistory();

      print(
        "Search history fetched. Unsaved: ${recentUnsavedSearches.length}, Saved: ${recentSavedSearches.length}",
      );
    }
  }

  Future<void> _saveSearch(EventSearchDTO search) async {
    try {
      // Use the server-generated timestamp from the EventSearchDTO
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
      await api.searchesSavedPost(
        eventSearchSaveDTO: EventSearchSaveDTO(
          (b) => b..createdAt = search.createdAt,
        ),
      );

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Search saved!')));

      // Re-fetch history to update the UI correctly
      await _fetchSearchHistory();
    } catch (e) {
      print("Error saving search: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to save search')));
    }
  }

  Future<void> _unsaveSearch(EventSearchDTO search) async {
    try {
      // Use the server-generated timestamp from the EventSearchDTO
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
      await api.searchesSavedDelete(
        eventSearchSaveDTO: EventSearchSaveDTO(
          (b) => b..createdAt = search.createdAt,
        ),
      );

      // Re-fetch history to update the UI correctly
      await _fetchSearchHistory();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Search unsaved')));
    } catch (e) {
      print("Error unsaving search: $e");
    }
  }

  Future<void> _cancelEvent(String eventId) async {
    try {
      setState(() => isLoading = true);
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();

      await api.eventIdDelete(eventId: eventId);

      await fetchEvents();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event canceled successfully!')),
      );
    } catch (e) {
      print("Error canceling event: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to cancel event')));
      setState(() => isLoading = false);
    }
  }

  void _editEvent(EventData event) {
    Navigator.pop(context);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditEventScreen(
          event: event,
          onEventUpdated: fetchEvents,
        ),
      ),
    );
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
      print("Fetching events with query: '$searchQuery'");

      final response = await api.rootGet(
        name: searchQuery.isNotEmpty ? searchQuery : null,
        startDate: DateTime.tryParse(startDate ?? ""),
        endDate: DateTime.tryParse(endDate ?? ""),
        lat: lat ?? userLat,
        lon: lon ?? userLon,
        radiusMeters: (radius ?? radiusMeters).toInt(),
        maxPrice: maxPrice ?? this.maxPrice,
      );
      final friendsResponse = await api.friendsAttendingGet();
      if (response.data == null) {
        print("Failed to load events: response is null");
        setState(() => isLoading = false);
        return;
      } else {
        setState(() {
          events = response.data!
              .where((e) => !(e.isCanceled ?? false))
              .map<EventData>((e) {
            final dateTime = e.dateTime.toLocal();
            final formattedDateTime =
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
                  "date": formattedDateTime,
                  "description": e.description,
                  "ticketsLeft": e.internalTicketCount.toString(),
                  "distance": distanceDisplay,
                  "location":
                      (e.location.latitude != null &&
                          e.location.longitude != null)
                      ? "${e.location.latitude!.toStringAsFixed(4)}, ${e.location.longitude!.toStringAsFixed(4)}"
                      : "Coordinates N/A",
                  "price": e.minimumPrice?.toString() ?? "",
                  "createdBy": "External Host",
                  "isUserAttending": "false"
                };
              })
              .toList();

          friendEvents = friendsResponse.data!.map<Map<String, String>>((e) {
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
              "location":
                  (e.location.latitude != null && e.location.longitude != null)
                  ? "${e.location.latitude!.toStringAsFixed(4)}, ${e.location.longitude!.toStringAsFixed(4)}"
                  : "Coordinates N/A",
              "price": e.minimumPrice?.toString() ?? "",
              "createdBy": "External Host",
              "isUserAttending": "false",
              "isUserCreator": "true", 
              "isCanceled": (e.isCanceled ?? false).toString(), 
              "fullDateTimeIso": e.dateTime.toLocal().toIso8601String(),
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

      final searches = response.data;
      print("Received search history response");
      print("Saved searches: ${searches?.recentSavedSearches?.length ?? 0}");
      print(
        "Unsaved searches: ${searches?.recentUnsavedSearches?.length ?? 0}",
      );

      setState(() {
        recentSavedSearches =
            (searches?.recentSavedSearches ?? BuiltList<EventSearchDTO>())
                .toList();
        recentUnsavedSearches =
            (searches?.recentUnsavedSearches ?? BuiltList<EventSearchDTO>())
                .toList();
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
        content: Text("Reminder set for ${event["name"] ?? 'this event'}!"),
      ),
    );
  }
  
  void _confirmDelete(BuildContext context, EventData event) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Event Cancellation'),
          content: Text(
            'Are you sure you want to cancel the event: "${event["name"] ?? 'this event'}"? This action cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Keep Event'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                final eventId = event["id"];
                if (eventId != null) {
                  _cancelEvent(eventId);
                }
              },
              child: const Text(
                'Cancel Event',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteComment(String eventId, String commentId) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Delete Comment?"),
          content: const Text("This action cannot be undone."),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(ctx),
            ),
            TextButton(
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.pop(ctx);
                _deleteComment(eventId, commentId);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteComment(String eventId, String commentId) async {
    try {
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();

      await api.eventIdCommentsCommentIdDelete(
        eventId: eventId,
        commentId: commentId,
      );

      // Remove from main page comments
      setState(() {
        _currentComments.removeWhere((c) => c.commentId == commentId);
      });

      // Remove from modal comments
      if (modalSetState != null) {
        modalSetState!(() {
          modalComments.removeWhere((c) => c.commentId == commentId);
        });
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Comment deleted.")));
    } catch (e) {
      print("Error deleting comment: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to delete comment.")),
      );
    }
  }

  generateSpots(EventData event) {
    final random = Random(event.hashCode);
    return List.generate(10, (index) => FlSpot(index.toDouble(), random.nextInt(100).toDouble())) + [FlSpot(10, double.parse(event['price']!))];
  }

  StateSetter? modalSetState;
  List<CommentDTO> modalComments = [];
  bool modalLoading = true;
  void _showEventDetails(EventData event) async {
    final bool isUserAttending = event["isUserAttending"] == "true";
    final bool isUserCreator = event["isUserCreator"] == "true";

    final String? eventId = event["id"];
    if (eventId != null) {
      // TRACKING: Increment popularity for DETAIL view
      _trackInteraction(eventId);

      // _commentController.clear();

      // Initial state before comments load
      modalComments = [];
      modalLoading = true;

      _loadCommentsForEvent(eventId).then((_) {
        if (modalSetState != null) {
          modalSetState!(() {
            modalComments = List.from(_currentComments);
            modalLoading = false;
          });
        }
      });
    }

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
    final authApi = ApiHandler.instance!.AuthApiHandle.getDefaultApi();
    final user = await authApi.meGet();
    var listings; 
    try {
      listings = await ApiHandler.instance!.EventsApiHandle.getDefaultApi().eventIdListingsGet(eventId: event["id"]!);
    } catch (e) {
      print("Error fetching event listings: $e");
      listings = null;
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
                        if (event["distance"]?.isNotEmpty ?? false) ...[
                          const Icon(Icons.near_me, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            "< " + event["distance"]!,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ]
                      ],
                    ),
                    const SizedBox(height: 8), 

                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 20),
                        const SizedBox(width: 8),
                        Flexible( 
                          child: Text(
                            event["location"] ?? "Location Not Set",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text("Current weather (placeholder): 52ºF"),
                    const SizedBox(height: 10),
                    const Text(
                      "Event Description:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event["description"] ??
                          "No detailed description provided.",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    if (listings?.data?.minimumPrice != null) ...[
                      const Text(
                        "Ticket Price:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "\$${listings?.data?.minimumPrice?.toStringAsFixed(2)}",
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                    ],

                    const Divider(),
                    const SizedBox(height: 10),
                    Text("Hosted by: ${event["createdBy"] ?? "Anonymous"}"),
                    Text("On: ${listings?.data?.platform ?? "Boilertickets"}"),
                    const SizedBox(height: 8),
                    // Text("${listings?.data ?? ""}"), // debug print
                    Text("Tickets Left: ${listings?.data?.offeringCount ?? 'TBD'}"),
                    const SizedBox(height: 16),
                    Text("Offerings on ${listings?.data?.platform ?? "Boilertickets"}:"),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var offering in listings?.data?.listings ?? [])
                            Padding(
                              padding: const EdgeInsets.all( 12.0),
                              child:  Text(" " + offering.toString() + " "),
                            )
                          // Add more Text widgets as needed
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (eventId != null) {
                            _trackInteraction(eventId);
                          }
                          
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(snackBarMessage)),
                          );
                          launchUrl(Uri.parse(listings?.data?.link ?? "invalid"));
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
                    
                    if (isUserCreator)
                      Padding(
                        padding: const EdgeInsets.only(top: 20.0),
                        child: Column(
                          children: [
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      _editEvent(event);
                                    },
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    label: const Text(
                                      "Edit",
                                      style: TextStyle(fontSize: 18, color: Colors.blue),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 15),
                                      side: const BorderSide(color: Colors.blue),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _confirmDelete(context, event);
                                    },
                                    icon: const Icon(Icons.close, color: Colors.red),
                                    label: const Text(
                                      "Cancel",
                                      style: TextStyle(fontSize: 18, color: Colors.red),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 15),
                                      side: const BorderSide(color: Colors.red),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 8),
                    EventQAWidget(
                      eventId: eventId!,
                      isHost: isUserCreator,
                    ),        
                    // ---------- COMMENTS SECTION ----------
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text(
                      "Comments",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    StatefulBuilder(
                      builder: (context, setState) {
                        modalSetState =
                            setState; // SAVE so loader can update modal

                        if (modalLoading) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 16.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (modalComments.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Text(
                              "No comments yet. Be the first to comment!",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: modalComments.length,
                          itemBuilder: (context, index) {
                            final c = modalComments[index];
                            final bool isMine =
                                c.userId ==
                                user
                                    .data
                                    ?.userId; // chrisEvans delete comment part

                            return ListTile(
                              dense: true,
                              leading: const Icon(Icons.person, size: 20),

                              title: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      c.username ?? "Anonymous",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),

                                  if (isMine)
                                    PopupMenuButton<String>(
                                      padding: EdgeInsets.zero,
                                      onSelected: (value) {
                                        if (value == 'delete') {
                                          _confirmDeleteComment(
                                            eventId!,
                                            c.commentId!,
                                          );
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                              ),
                                              SizedBox(width: 8),
                                              Text("Delete"),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),

                              subtitle: Text(
                                c.content ?? "",
                                style: const TextStyle(fontSize: 14),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _commentController,
                            minLines: 1,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText: "Write a comment...",
                              border: OutlineInputBorder(),
                            ),
                            onSubmitted: (_) {
                              final id = eventId;
                              if (id != null && !_isSubmittingComment) {
                                _submitCommentForEvent(id);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: _isSubmittingComment
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.send),
                          onPressed: _isSubmittingComment
                              ? null
                              : () {
                                  final id = eventId;
                                  if (id != null) {
                                    _submitCommentForEvent(id);
                                  }
                                },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                      Text("Price history:"),
                      SizedBox(height: 300, width: MediaQuery.of(context).size.width * 0.8, child:
                      LineChart(
                        LineChartData(
                          lineBarsData: [
                            LineChartBarData(
                              spots:
                                generateSpots(event),
                            ),
                          ],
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
              Row( children: [
              if (event["price"] != null && event["price"]!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  "Price: \$${event["price"]}",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                Builder(
                  builder: (ctx) {
                    return IconButton(
                      icon: const Icon(Icons.share),
                      tooltip: 'Share Draft',
                      onPressed: () {
                        final String eventName = _nameController.text.isNotEmpty 
                            ? _nameController.text 
                            : "New Event";
                        final String date = "${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}";
                        final String time = _selectedTime.format(context);
                        
                        final String shareText = 
                            "I'm planning an event: $eventName\n"
                            "On $date at $time\n"
                            "${event["description"]}";

                        final box = ctx.findRenderObject() as RenderBox?;

                        Share.share(
                          shareText,
                          subject: "Draft Event: $eventName",
                          sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
                        );
                      },
                    );
                  },
                ),],
              ]),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreateEventDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      builder: (context) => CreateEventForm(
        onEventCreated: () {
          fetchEvents();
        },
      ),
    );
  }
  Future<void> fetchContacts(BuildContext context) async {
    if (!await FlutterContacts.requestPermission()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Permission not granted")));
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
      developer.log(
        "Cannot load contacts: User not authenticated after retries",
      );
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
        userContactsRequest: UserContactsRequest(
          (b) => b..phoneNumbers.replace(phoneNumbers),
        ),
      );

      if (fetchedContacts.data != null) {
        for (var contact in fetchedContacts.data!) {
          contacts.add(
            Row(
              children: [
                Text(
                  (contact.firstName ?? "") + " " + (contact.lastName ?? ""),
                ),
                IconButton(
                  onPressed: () async {
                    try {
                      await apiSocial.meFriendsPost(
                        friendRequest: FriendRequest(
                          (b) => b..email = contact.username!,
                        ),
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
              builder: (context) => Dialog(child: Column(children: contacts)),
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
    // Please note that sliding box doesnt correctly work with hot reloads
    final filteredEvents = events
        .where(
          (event) =>
              event["name"]!.toLowerCase().contains(searchQuery) ||
              event["description"]!.toLowerCase().contains(searchQuery),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text("Where to next?"),
        actions: [
          IconButton(
            icon: Icon(Icons.bookmark),
            tooltip: "My events",
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => EventsPage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.chat),
            tooltip: 'Chat',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => AllChatsPage()));
            },
          ),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateEventDialog(context),
        icon: const Icon(Icons.add),
        label: const Text("Create"),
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
            crossAxisAlignment: CrossAxisAlignment.start,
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
                    icon: Icon(
                      _isSearchSaved(searchController.text.trim())
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                    ),
                    onPressed: () async {
                      final currentQuery = searchController.text.trim();

                      if (currentQuery.isNotEmpty) {
                        final query = currentQuery.toLowerCase();
                        final existingSearch = _findSearchByQuery(query);

                        if (existingSearch != null) {
                          if (_isSearchSaved(query)) {
                            // If already saved, allow unsaving
                            await _unsaveSearch(existingSearch);
                          } else {
                            // If found (and unsaved), allow saving
                            await _saveSearch(existingSearch);
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Perform search first to log it, then save.',
                              ),
                            ),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Enter a search query to save.'),
                          ),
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
              // FIX APPLIED HERE: Show if focused AND there are any recent searches (saved or unsaved)
              if (_isSearchFocused && _recentSearches.isNotEmpty)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: Card(
                    margin: const EdgeInsets.only(top: 2.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            10.0,
                            8.0,
                            10.0,
                            4.0,
                          ),
                          child: Text(
                            "Recent Searches",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _recentSearches.length,
                            itemBuilder: (context, index) {
                              final query = _recentSearches[index];
                              return ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 0,
                                ),
                                leading: const Icon(Icons.history, size: 18),
                                title: Text(
                                  query,
                                  style: const TextStyle(fontSize: 16),
                                ),
                                onTap: () {
                                  setState(() {
                                    searchController.text = query;
                                    searchQuery = query.toLowerCase();
                                    _isSearchFocused = false;
                                    _searchFocusNode.unfocus();
                                  });
                                  _submitSearch(query);
                                },
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        _isSearchSaved(query)
                                            ? Icons.bookmark
                                            : Icons.bookmark_border,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        final search = _findSearchByQuery(
                                          query,
                                        );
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
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                "Care to join your friends?",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: "Inter"),
              ),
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
              Text(
                "Discover events",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(width: MediaQuery.of(context).size.width, child: SegmentedButton<bool>(
                selected: {isRecommended},
                onSelectionChanged: (value) =>
                    setState(() => isRecommended = value.first),
                style: ButtonStyle(
                  shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  backgroundColor: WidgetStateProperty.all(UIVariables.buttonAccentColor),
                  side: WidgetStateProperty.all(BorderSide(color: Colors.transparent, width: 0)),
                ),
                segments: [
                  ButtonSegment(value: true, label: Text("Recommended")),
                  ButtonSegment(value: false, label: Text("All")),
                ],
              ),
              ),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : isRecommended
                    ? (recommendedEvents.isEmpty
                          ? const Center(
                              child: Text("No recommended events found."),
                            )
                          : ListView.builder(
                              itemCount: recommendedEvents.length,
                              itemBuilder: (context, index) {
                                final event = recommendedEvents[index];
                                return buildEventCard(event);
                              },
                            ))
                    : (events.isEmpty
                          ? const Center(child: Text("No events found."))
                          : ListView.builder(
                              itemCount: events.length,
                              itemBuilder: (context, index) {
                                final event = events[index];
                                return buildEventCard(event);
                              },
                            )),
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
              // RESET BUTTON ADDED FOR STORY #4
              actions: [
                TextButton(
                  onPressed: () {
                    // Reset Logic
                    setState(() {
                      radiusMeters = 5000;
                      minPriceController.clear();
                      maxPriceTextController.clear();
                      maxPrice = 1000;
                      // Refetch defaults
                      fetchEvents();
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Filters reset')),
                    );
                  },
                  child: const Text("Reset Filters"),
                ),
              ],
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
                  ListTile(
                    title: const Text('Sort by Popularity'),
                    leading: const Icon(Icons.trending_up),
                    onTap: () async {
                      Navigator.pop(context); 
                      setState(() => isLoading = true);

                      try {
                        final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();

                        final Map<String, int> popScores = {};

                        final futures = events.map((event) async {
                          final id = event["id"];
                          if (id != null) {
                            try {
                              // Call the specific endpoint for this event
                              final response = await api.eventIdPopularityGet(eventId: id);
                              // Store the result (default to 0 if null)
                              popScores[id] = response.data ?? 0;
                            } catch (e) {
                              print("Failed to fetch popularity for $id: $e");
                              popScores[id] = 0;
                            }
                          }
                        });

                        // Wait for all API calls to complete
                        await Future.wait(futures);

                        // Sort the local list based on the fetched values
                        setState(() {
                          events.sort((a, b) {
                            final idA = a["id"];
                            final idB = b["id"];
                            final scoreA = popScores[idA] ?? 0;
                            final scoreB = popScores[idB] ?? 0;
                            
                            // Sort descending (highest popularity first)
                            return scoreB.compareTo(scoreA);
                          });
                          isLoading = false;
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sorted by Popularity')),
                        );
                      } catch (e) {
                        print("Error during popularity sort: $e");
                        setState(() => isLoading = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Failed to sort by popularity')),
                        );
                      }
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
                  const Divider(),
                  const SizedBox(height: 10),
                  const Text(
                    "Filter by Price",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  // MIN PRICE INPUT
                  const SizedBox(height: 10),
                  TextField(
                    controller: minPriceController,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: "Minimum Price",
                      prefixText: "\$ ",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  // MAX PRICE INPUT
                  const SizedBox(height: 10),
                  TextField(
                    controller: maxPriceTextController,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: "Maximum Price",
                      prefixText: "\$ ",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextButton(
                    onPressed: () async {
                      Navigator.pop(context);

                      double? minPrice = double.tryParse(
                        minPriceController.text.trim(),
                      );
                      double? maxPrice = double.tryParse(
                        maxPriceTextController.text.trim(),
                      );

                      // Always call backend using maxPrice (if user entered it)
                      setState(() => isLoading = true);
                      await fetchEvents(maxPrice: maxPrice ?? this.maxPrice);

                      // Additional frontend min-price filtering
                      if (minPrice != null) {
                        setState(() {
                          events = events.where((event) {
                            final p = double.tryParse(event["price"] ?? "");
                            if (p == null) return false;
                            return p >= minPrice;
                          }).toList();
                        });
                      }

                      // Also apply maxPrice on frontend for safety (optional)
                      if (maxPrice != null) {
                        setState(() {
                          events = events.where((event) {
                            final p = double.tryParse(event["price"] ?? "");
                            if (p == null) return false;
                            return p <= maxPrice;
                          }).toList();
                        });
                      }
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
}