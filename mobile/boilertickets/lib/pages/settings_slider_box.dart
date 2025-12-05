import 'package:boilertickets/api_handler.dart';
import 'package:flutter/material.dart';
import 'package:boilertickets/variables.dart';
import 'package:boilertickets/ui_variables.dart';
import 'dart:developer' as developer;
import 'package:boilertickets/ui_elements.dart';

class SettingsSliderBox extends StatefulWidget {
  const SettingsSliderBox({super.key});

  @override
  State<SettingsSliderBox> createState() => _SettingsSliderBoxState();
}

class _SettingsSliderBoxState extends State<SettingsSliderBox> {
  String? loggedInEmail;
  String? loggedInUsername;
  bool loading = true;

  // Local toggle copies for instant UI updates
  late bool allowFriendsToSeeEvents;
  late bool pushNotifications;
  late bool notifyAboutEventsNearby;

  @override
  void initState() {
    super.initState();
    allowFriendsToSeeEvents = Variables.allowFriendsToSeeEvents;
    pushNotifications = Variables.pushNotifications;
    notifyAboutEventsNearby = Variables.notifyAboutEventsNearby;
    _loadLoggedInUser();
  }

  Future<void> _loadLoggedInUser() async {
    setState(() {
      loading = true;
    });
    try {
      final api = ApiHandler.instance!.AuthApiHandle.getDefaultApi();
      final response = await api.meGet();

      setState(() {
        loggedInEmail = response.data?.email;
        loggedInUsername = response.data?.username ?? response.data?.email;

        // Update Variables for UI consistency
        if (response.data?.firstname != null) Variables.firstName = response.data!.firstname!;
        if (response.data?.lastname != null) Variables.lastName = response.data!.lastname!;
        if (response.data?.email != null) Variables.email = response.data!.email!;
        loading = false;
      });

      developer.log("Loaded logged-in email: $loggedInEmail, username: $loggedInUsername");
    } catch (e) {
      developer.log("Error fetching logged-in user: $e");
      setState(() {
        loggedInEmail = null;
        loggedInUsername = null;
        loading = false;
      });
    }
  }

  void selectNewPhoto() {
    developer.log("Select New Photo");
  }

  void changeAccountInformation() {
    developer.log("Change Account Information");
  }

  void confirmDelete(BuildContext context) {
    developer.log("Confirming delete profile");
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: const Text('Confirm Deletion'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Are you sure you want to delete your profile? This action cannot be undone.',
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        onPressed: () async {
                          try {
                            final api = ApiHandler.instance!.AuthApiHandle.getDefaultApi();
                            await api.meDelete();
                            ApiHandler.instance!.setBearerAuth("");
                            Variables.firstName = "";
                            Variables.lastName = "";
                            Variables.email = "";
                          } catch (e) {
                            developer.log("Error deleting user: $e");
                          } finally {
                            Navigator.popUntil(context, (route) => route.isFirst);
                          }
                        },
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget buildBadgeCard(String badgeName, IconData icon, Color color) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 32, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            badgeName,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget buildTrophyCase() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.amber.withOpacity(0.1),
            Colors.orange.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: Colors.amber,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                "Trophy Case",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              buildBadgeCard(
                "Joined\nBoilerTickets",
                Icons.waving_hand,
                Colors.blue,
              ),
              // Only grant "1 Year Member" if email matches
              if (loggedInEmail == "chrisEvans@gmail.com")
                buildBadgeCard(
                  "1 Year\nMember",
                  Icons.cake,
                  Colors.purple,
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Settings",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          buildTrophyCase(),
          const SizedBox(height: 24),

          Row(children: [
            const Text("First Name: "),
            Text(Variables.firstName),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            const Text("Last Name: "),
            Text(Variables.lastName),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            const Text("Email: "),
            Text(Variables.email),
          ]),
          const SizedBox(height: 16),

          Row(
            children: [
              const Expanded(child: Text("Allow friends to see my events:")),
              Switch(
                value: allowFriendsToSeeEvents,
                onChanged: (value) {
                  setState(() {
                    allowFriendsToSeeEvents = value;
                    Variables.allowFriendsToSeeEvents = value;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(child: Text("Push Notifications:")),
              Switch(
                value: pushNotifications,
                onChanged: (value) {
                  setState(() {
                    pushNotifications = value;
                    Variables.pushNotifications = value;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(child: Text("Notify about events nearby:")),
              Switch(
                value: notifyAboutEventsNearby,
                onChanged: (value) {
                  setState(() {
                    notifyAboutEventsNearby = value;
                    Variables.notifyAboutEventsNearby = value;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              const Text("Select New Photo:"),
              IconButton(
                onPressed: () => selectNewPhoto(),
                icon: const Icon(Icons.add),
                color: UIVariables.buttonAccentColor,
              ),
            ],
          ),
          const SizedBox(height: 16),

          BoilerTicketsButton(
            text: "Change Account Information",
            onPressed: () => changeAccountInformation(),
            bgColor: UIVariables.buttonAccentColor,
            textColor: UIVariables.buttonTextColor,
          ),
          const SizedBox(height: 16),
          BoilerTicketsButton(
            text: "Delete Profile",
            onPressed: () => confirmDelete(context),
            bgColor: UIVariables.buttonAccentColor,
            textColor: UIVariables.buttonTextColor,
          ),

          const SizedBox(height: 12),
          if (loading) const Text("Loading user info..."),
          if (!loading && loggedInUsername != null) Text("Signed in as: $loggedInUsername"),
        ],
      ),
    );
  }
}
