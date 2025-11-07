// ** DISCLAIMER ** chris, oct 12 2025
// This is a placeholder Profile Page for demonstration purposes.
// The page with corresponding actual DB connection will be implemented later with proper user authentication.
import 'package:boilertickets/api_handler.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:boilertickets/ui_variables.dart';

class FriendSettingsWidget extends StatefulWidget {
  const FriendSettingsWidget({super.key});

  @override
  State<FriendSettingsWidget> createState() => _FriendSettingsWidgetState();
}

class _FriendSettingsWidgetState extends State<FriendSettingsWidget> {
  List<String> friends = [];
  List<String> pendingRequests = [];
  bool isLoading = true;
  bool isModifying = false; // toggle for modify mode

  @override
  void initState() {
    super.initState();
    fetchFriends();
    fetchPendingRequests();
  }

  String currentUser =
      'gabriel'; // change to 'gabriel' to simulate the other user

  // GET request to /friends/$currentUser
  Future<void> fetchFriends() async {
    try {
      final api = ApiHandler.instance!.SocialApiHandle.getDefaultApi();


      final response = await api.meFriendsGet();
      if (response.data != null) {

        setState(() {
          friends = response.data!.map((friend) => friend.username!).toList();
          isLoading = false;
        });
      } else {
        print('Failed to load friends');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching friends: $e');
      ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Cannot get list of friends",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: "Inter",
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height - 150, top: 16, left: 16, right: 16),
        duration: const Duration(seconds: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: UIVariables.errorColor,
      ),
      );
      setState(() => isLoading = false);
    }
  }

  // GET /friends/pending/{username}
  Future<void> fetchPendingRequests() async {
    try {
      // final response = await http.get(
      //   Uri.parse('http://127.0.0.1:8080/friends/pending/$currentUser'),
      //   headers: {'X-Session-Token': 'Bearer $authToken'},
      // );

      // if (response.statusCode == 200) {
      //   final data = json.decode(response.body);
      //   setState(() {
      //     pendingRequests = List<String>.from(data['pending_requests']);
      //   });
      // } else {
      //   print(
      //     'Failed to load pending requests. Status code: ${response.statusCode}',
      //   );
      // }
    } catch (e) {
      print('Error fetching pending requests: $e');
    }
  }

  // POST /friends/request
  Future<void> sendFriendRequest(String username) async {
    if (username.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a username')));
      return;
    }

    try {
      // final response = await http.post(
      //   Uri.parse('http://127.0.0.1:8080/friends/request'),
      //   headers: {
      //     'Content-Type': 'application/json',
      //     'X-Session-Token': 'Bearer $authToken',
      //   },
      //   body: json.encode({'from_user': currentUser, 'to_user': username}),
      // );

      // if (response.statusCode == 200) {
      //   ScaffoldMessenger.of(
      //     context,
      //   ).showSnackBar(const SnackBar(content: Text('Friend request sent!')));
      // } else if (response.statusCode == 404) {
      //   // Backend says: user not found
      //   final data = json.decode(response.body);
      //   final msg = data['detail'] ?? 'User not found.';
      //   ScaffoldMessenger.of(
      //     context,
      //   ).showSnackBar(SnackBar(content: Text('Invalid input: $msg')));
      // } else if (response.statusCode == 400) {
      //   // e.g. already friends, duplicate request, or self-request
      //   final data = json.decode(response.body);
      //   final msg = data['detail'] ?? 'Invalid request.';
      //   ScaffoldMessenger.of(
      //     context,
      //   ).showSnackBar(SnackBar(content: Text(msg)));
      // } else {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     SnackBar(content: Text('Unexpected error: ${response.statusCode}')),
      //   );
      // }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Network error: $e')));
    }
  }

  // POST /friends/respond
  Future<void> respondToRequest(String fromUser, bool accepted) async {
    try {
      // final response = await http.post(
      //   Uri.parse('http://127.0.0.1:8080/friends/respond'),
      //   headers: {
      //     'Content-Type': 'application/json',
      //     'X-Session-Token': 'Bearer $authToken',
      //   },
      //   body: json.encode({
      //     'from_user': fromUser,
      //     'to_user': '$currentUser',
      //     'accepted': accepted,
      //   }),
      // );

      // if (response.statusCode == 200) {
      //   final data = json.decode(response.body);
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     SnackBar(content: Text(data['message'] ?? 'Action complete')),
      //   );
      //   fetchFriends();
      //   fetchPendingRequests();
      // } else {
      //   print('Failed to respond to request: ${response.statusCode}');
      // }
    } catch (e) {
      print('Error responding to request: $e');
    }
  }

  // POST /friends/remove --> wonder if this should be DELETE Rest api
  Future<void> removeFriend(String target) async {
    try {
      // final response = await http.post(
      //   Uri.parse('http://127.0.0.1:8080/friends/remove'),
      //   headers: {
      //     'Content-Type': 'application/json',
      //     'X-Session-Token': 'Bearer $authToken',
      //   },
      //   body: json.encode({'user': '$currentUser', 'target': target}),
      // );

      // if (response.statusCode == 200) {
      //   final data = json.decode(response.body);
      //   ScaffoldMessenger.of(
      //     context,
      //   ).showSnackBar(SnackBar(content: Text(data['message'])));
      //   fetchFriends();
      // } else {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     SnackBar(content: Text('Failed: ${response.statusCode}')),
      //   );
      // }
    } catch (e) {
      print('Error removing friend: $e');
    }
  }

  void showFriendsAttendedEventsDialog() {
    showDialog(
      context: context,
      builder: (context) => FutureBuilder(
        future: _fetchFriendsAttendedEvents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Dialog(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text('Loading past and future...'),
                  ],
                ),
              ),
            );
          }
          
          if (snapshot.hasError) {
            return Dialog(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error loading events: ${snapshot.error}'),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),
            );
          }
          
          final eventsPast = snapshot.data?[0] ?? [];
          final eventsFuture = snapshot.data?[1] ?? [];
          
          return Dialog(
            child: _FriendsEventsDialogContent(
              eventsPast: eventsPast,
              eventsFuture: eventsFuture,
            ),
          );
        },
      ),
    );
  }

  Future<List<List<String>>> _fetchFriendsAttendedEvents() async {
    // Ensure HistoryApiHandle has auth interceptors if authToken exists
    // Re-apply auth to ensure it's set correctly
    if (authToken != null && ApiHandler.instance != null) {
      ApiHandler.instance!.setBearerAuth(authToken!);
    }
    final api = ApiHandler.instance!.HistoryApiHandle.getDefaultApi();
    final eventApi = ApiHandler.instance!.EventsApiHandle.getDefaultApi();
    final responsePast = await api.friendsAttendedEventsGet();
    final responseFuture = await eventApi.friendsAttendingGet();
    List<String> eventPastNames = [];
    for (var eventId in responsePast.data!) {
      final eventResponse = await eventApi.eventIdGet(eventId: eventId);
      eventPastNames.add(eventResponse.data!.name);
    }
    List<String> eventFutureNames = [];
    for (var event in responseFuture.data!) {;
      eventFutureNames.add(event.name);
    }
    return [eventPastNames, eventFutureNames];
  }

  // removes illegal Expanded widgets (causing render crash issues)
  // replaces with direct ...map() expansions
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ** Friends Section Header **
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Friends:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: _showFriendRequestDialog,
                    child: const Text('Send Request'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        isModifying = !isModifying;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isModifying
                          ? Colors.orange
                          : Colors.blue,
                    ),
                    child: Text(isModifying ? 'Done' : 'Modify'),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),
          TextButton(child: Text("Timeline"), onPressed: () => showFriendsAttendedEventsDialog()),
          const SizedBox(height: 10),
          // ** Friends List **
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (friends.isEmpty)
            const Text('No friends found.')
          else
            ...friends.map(
              (friend) => Card(
                child: Text(friend),
              ),
            ),

          const SizedBox(height: 20),

          // ** Pending Requests Section **
          const Text(
            'Pending Requests:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          if (pendingRequests.isEmpty)
            const Text('No pending requests.')
          else
            ...pendingRequests.map(
              (sender) => Card(
                child: ListTile(
                  title: Text('$sender sent you a friend request'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () => respondToRequest(sender, true),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => respondToRequest(sender, false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Friend request dialog
  void _showFriendRequestDialog() {
    final TextEditingController _controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Friend Request'),
        content: TextField(
          controller: _controller,
          decoration: const InputDecoration(hintText: 'Enter username'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await sendFriendRequest(_controller.text);
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }
}

class _FriendsEventsDialogContent extends StatefulWidget {
  final List<String> eventsPast;
  final List<String> eventsFuture;

  const _FriendsEventsDialogContent({
    required this.eventsPast,
    required this.eventsFuture,
  });

  @override
  State<_FriendsEventsDialogContent> createState() => _FriendsEventsDialogContentState();
}

class _FriendsEventsDialogContentState extends State<_FriendsEventsDialogContent> {
  bool past = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Events by your friends:',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SegmentedButton<bool>(
            selected: {past},
            onSelectionChanged: (value) {
              setState(() {
                past = value.first;
              });
            },
            segments: [
              ButtonSegment(value: true, label: Text("Past")),
              ButtonSegment(value: false, label: Text("Future")),
            ],
          ),
          const SizedBox(height: 16),
          if (widget.eventsPast.isEmpty && widget.eventsFuture.isEmpty)
            const Text('No events attended')
          else if (past)
            SizedBox(
              height: 300,
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: widget.eventsPast.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(widget.eventsPast[index]),
                  );
                },
              ),
            )
          else
            SizedBox(
              height: 300,
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: widget.eventsFuture.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(widget.eventsFuture[index]),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
