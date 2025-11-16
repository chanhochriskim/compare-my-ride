import 'package:boilertickets/api_handler.dart';
import 'package:flutter/material.dart';
import 'package:boilertickets/variables.dart';
import 'package:boilertickets/ui_variables.dart';
import 'dart:developer' as developer;
import 'package:boilertickets/ui_elements.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class SettingsSliderBox extends StatefulWidget {
  const SettingsSliderBox({super.key});

  @override
  State<SettingsSliderBox> createState() => _SettingsSliderBoxState();
}

class _SettingsSliderBoxState extends State<SettingsSliderBox> {
  void selectNewPhoto() {
    developer.log("Select New Photo");
  }

  void changeAccountInformation() {
    developer.log("Change Account Information");
  }

  void confirmDelete(BuildContext context) {
    developer.log("Confirming delte profile");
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
                  ListTile(
                    title: const Text('Confirm destructive action'),
                    onTap: () {
                      ApiHandler.instance!.AuthApiHandle.getDefaultApi().meDelete();
                      ApiHandler.instance!.setBearerAuth("");
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void changeColorScheme(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Column(
            children: [
              Text("Change Color Scheme"),
              ColorPicker(
                pickerColor: UIVariables.buttonAccentColor,
                onColorChanged: (color) {
                  setState(() {
                  UIVariables.buttonAccentColor = color;
                });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Settings",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          Row(children: [Text("First Name: "), Text(Variables.firstName)]),
          SizedBox(height: 8),
          Row(children: [Text("Last Name: "), Text(Variables.lastName)]),
          SizedBox(height: 8),
          Row(children: [Text("Email: "), Text(Variables.email)]),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text("Allow friends to see my events:")),
              Switch(
                value: Variables.allowFriendsToSeeEvents,
                onChanged: (value) => Variables.allowFriendsToSeeEvents = value,
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text("Push Notifications:")),
              Switch(
                value: Variables.pushNotifications,
                onChanged: (value) => Variables.pushNotifications = value,
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text("Notify about events nearby:")),
              Switch(
                value: Variables.notifyAboutEventsNearby,
                onChanged: (value) => Variables.notifyAboutEventsNearby = value,
              ),
            ],
          ),
          SizedBox(height: 16),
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
          BoilerTicketsButton(
            text: "Change color scheme",
            onPressed: () => changeColorScheme(context),
            bgColor: UIVariables.buttonAccentColor,
            textColor: UIVariables.buttonTextColor,
          ),
          SizedBox(height: 16),
          BoilerTicketsButton(
            text: "Change Account Information",
            onPressed: () => changeAccountInformation(),
            bgColor: UIVariables.buttonAccentColor,
            textColor: UIVariables.buttonTextColor,
          ),
          SizedBox(height: 16),
          BoilerTicketsButton(
            text: "Delete Profile",
            onPressed: () => confirmDelete(context),
            bgColor: UIVariables.buttonAccentColor,
            textColor: UIVariables.buttonTextColor,
          ),
        ],
      ),
    );
  }
}
