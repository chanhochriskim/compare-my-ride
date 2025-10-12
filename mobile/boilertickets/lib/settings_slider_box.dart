import 'package:flutter/material.dart';
import 'package:flutter_sliding_box/flutter_sliding_box.dart';
import 'package:boilertickets/variables.dart';
import 'package:boilertickets/ui_variables.dart';
import 'dart:developer' as developer;
import 'package:boilertickets/ui_elements.dart';

class SettingsSliderBox extends StatelessWidget {

  const SettingsSliderBox({super.key});

  void selectNewPhoto() {
    developer.log("Select New Photo");
  }

  void changeAccountInformation() {
    developer.log("Change Account Information");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SlidingBox(
        body: Column(
          spacing: 16,
          children: [
            Text("Settings"),
            Row(
              children: [
                Text("First Name"),
                Text(Variables.firstName),
              ],
            ),
            Row(
              children: [
                Text("Last Name"),
                Text(Variables.lastName),
              ],
            ),
            Row(
              children: [
                Text("Email"),
                Text(Variables.email),
              ],
            ),
            Row(
              children: [
                Text("Allow friends to see my events:"),
                Switch(value: Variables.allowFriendsToSeeEvents, onChanged: (value) => Variables.allowFriendsToSeeEvents = value),
              ],
            ),
            Row(
              children: [
                Text("Push Notifications:"),
                Switch(value: Variables.pushNotifications, onChanged: (value) => Variables.pushNotifications = value),
              ],
            ),
            Row(
              children: [
                Text("Notify about events nearby:"),
                Switch(value: Variables.notifyAboutEventsNearby, onChanged: (value) => Variables.notifyAboutEventsNearby = value),
              ],
            ),
            Row(
              children: [
                Text("Select New Photo:"),
                IconButton(
                  onPressed: () => selectNewPhoto(),
                  icon: Icon(Icons.add),
                  color: UIVariables.buttonAccentColor,
                ),
              ],
            ),
          Spacer(),
          BoilerTicketsButton(
            text: "Change Account Information",
            onPressed: () => changeAccountInformation(),
            bgColor: UIVariables.buttonAccentColor,
            textColor: UIVariables.buttonTextColor,
          ),
          ],
        ),
      ),
    );
  }
}