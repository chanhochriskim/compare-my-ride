import 'package:events_api/events_api.dart';
import "package:boilertickets/api_handler.dart";
import "package:boilertickets/pages/friend_settings_widget.dart";
import "package:boilertickets/pages/settings_slider_box.dart";
import "package:boilertickets/pages/event_details_page.dart";
import "package:flutter/material.dart";
import "package:flutter_sliding_box/flutter_sliding_box.dart";
import "package:boilertickets/variables.dart";
import 'package:boilertickets/ui_variables.dart';
import 'package:built_collection/built_collection.dart';
import 'package:intl/intl.dart';

typedef EventData = Map<String, String>;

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
      appBar: AppBar(
        title: Text('Edit ${widget.event["name"]}'),
      ),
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
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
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
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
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
  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_onFocusChange);
    fetchEvents();
    _fetchSearchHistory();
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_onFocusChange);
    _searchFocusNode.dispose();
    searchController.dispose();
    super.dispose();
  }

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
  List<EventSearchDTO> sessionSearches = [];

  bool _isSearchFocused = false;
  final FocusNode _searchFocusNode = FocusNode();

  List<String> get _recentSearches {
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
    final saved = recentSavedSearches.where((e) => e.searchQuery == query);
    if (saved.isNotEmpty) return saved.first;

    final session = sessionSearches.where((e) => e.searchQuery == query);
    if (session.isNotEmpty) return session.first;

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
      await Future.delayed(const Duration(milliseconds: 500));
      await _fetchSearchHistory();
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

      await _fetchSearchHistory();

      setState(() {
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
      await _fetchSearchHistory();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Search unsaved')),
      );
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to cancel event')),
      );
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
  }) async {
    setState(() => isLoading = true);
    try {
      final api = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
      print("Fetching events with query: '$searchQuery'");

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
          events = response.data!
              .where((e) => !(e.isCanceled ?? false))
              .map<EventData>((e) {
            
            final dateTime = e.dateTime.toLocal();
            final formattedDateTime = DateFormat('MMM d, yyyy h:mm a').format(dateTime);
            double distanceMetersValue = radius ?? radiusMeters;
            String distanceDisplay = distanceMetersValue < 1000
                ? "${distanceMetersValue.toStringAsFixed(0)} m"
                : "${(distanceMetersValue / 1000).toStringAsFixed(2)} km";

            return {
              "id": e.eventId!,
              "name": e.name,
              "date": formattedDateTime,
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

  void _showEventDetails(EventData event) {
    final bool isUserAttending = event["isUserAttending"] == "true";
    final bool isUserCreator = event["isUserCreator"] == "true"; 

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
                        if (event["distance"]?.isNotEmpty ?? false) ...[
                          const Icon(Icons.near_me, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            event["distance"]!,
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
                                      "Edit Event",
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateEventDialog(context),
        icon: const Icon(Icons.add),
        label: const Text("Create Event"),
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
                          final currentQuery = searchController.text.trim();

                          if (currentQuery.isNotEmpty) {
                            final query = currentQuery.toLowerCase();

                            final existingSearch = _findSearchByQuery(query);

                            if (existingSearch != null) {
                              if (_isSearchSaved(query)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Search already saved!')),
                                );
                              } else {
                                await _saveSearch(existingSearch);
                              }
                            } else {
                              final newSearch = EventSearchDTO(
                                (b) => b
                                  ..searchQuery = currentQuery
                                  ..createdAt = DateTime.now().toUtc(),
                              );

                              await _saveSearch(newSearch);
                            }
                          } else {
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