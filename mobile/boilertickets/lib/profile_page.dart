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
  bool isLoading = true;

  
  List<String> attendingEvents = [];

  bool isLoadingFriends = true;
  bool isLoadingEvents = true;

  @override
  void initState() {
    super.initState();
    fetchFriends();
  }

  Future<void> fetchFriends() async {
    try {
      // replace localhost with your FastAPI URL (currently testing with mine)
      final response = await http.get(Uri.parse('http://10.0.2.2:8000/friends/chris'));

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Section'),
        centerTitle: true,
      ),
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

            // Friends section
            const Text(
              'Friends:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (isLoadingFriends)
              const Center(child: CircularProgressIndicator())
            else if (friends.isEmpty)
              const Text('No friends found.')
            else
              SizedBox(
                height: 150, // prevent conflict with the other list
                child: ListView.builder(
                  itemCount: friends.length,
                  itemBuilder: (context, index) {
                    return Card(
                      child: ListTile(
                        title: Text(friends[index]),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 30),

            // Events section
            const Text(
              'Will Attend Events:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (isLoadingEvents)
              const Center(child: CircularProgressIndicator())
            else if (attendingEvents.isEmpty)
              const Text('No upcoming events.')
            else
              Expanded(
                child: ListView.builder(
                  itemCount: attendingEvents.length,
                  itemBuilder: (context, index) {
                    return Card(
                      child: ListTile(
                        title: Text(attendingEvents[index]),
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
}
