// ** DISCLAIMER ** chris, oct 12 2025
// This is a placeholder Profile Page for demonstration purposes.
// The page with corresponding actual DB connection will be implemented later with proper user authentication.
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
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

  // GET request to /friends/chris
  Future<void> fetchFriends() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/friends/chris'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          friends = List<String>.from(data['friends']);
          isLoading = false;
        });
      } else {
        print('Failed to load friends. Status code: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching friends: $e');
      setState(() => isLoading = false);
    }
  }

  // GET /friends/pending/{username}
  Future<void> fetchPendingRequests() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/friends/pending/chris'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          pendingRequests = List<String>.from(data['pending_requests']);
        });
      } else {
        print(
          'Failed to load pending requests. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Error fetching pending requests: $e');
    }
  }

  // POST /friends/request
  Future<void> sendFriendRequest(String username) async {
    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/friends/request'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'from_user': 'chris', 'to_user': username}),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Friend request sent!')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send request: ${response.statusCode}'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // POST /friends/respond
  Future<void> respondToRequest(String fromUser, bool accepted) async {
    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/friends/respond'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'from_user': fromUser,
          'to_user': 'chris',
          'accepted': accepted,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Action complete')),
        );
        fetchFriends();
        fetchPendingRequests();
      } else {
        print('Failed to respond to request: ${response.statusCode}');
      }
    } catch (e) {
      print('Error responding to request: $e');
    }
  }

  // POST /friends/remove --> wonder if this should be DELETE Rest api
  Future<void> removeFriend(String target) async {
    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/friends/remove'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user': 'chris', 'target': target}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(data['message'])));
        fetchFriends();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: ${response.statusCode}')),
        );
      }
    } catch (e) {
      print('Error removing friend: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Section'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This is the Profile Section (placeholder)',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),

            // ** friends section **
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
            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (friends.isEmpty)
              const Text('No friends found.')
            else
              Expanded(
                child: ListView.builder(
                  itemCount: friends.length,
                  itemBuilder: (context, index) {
                    final friend = friends[index];
                    return Card(
                      child: ListTile(
                        title: Text(friend),
                        trailing: isModifying
                            ? IconButton(
                                icon: const Icon(
                                  Icons.remove_circle,
                                  color: Colors.red,
                                ),
                                onPressed: () => removeFriend(friend),
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 20),

            // ** pending requests section **
            const Text(
              'Pending Requests:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (pendingRequests.isEmpty)
              const Text('No pending requests.')
            else
              Expanded(
                child: ListView.builder(
                  itemCount: pendingRequests.length,
                  itemBuilder: (context, index) {
                    final sender = pendingRequests[index];
                    return Card(
                      child: ListTile(
                        title: Text('$sender sent you a friend request'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.check,
                                color: Colors.green,
                              ),
                              onPressed: () => respondToRequest(sender, true),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () => respondToRequest(sender, false),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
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
