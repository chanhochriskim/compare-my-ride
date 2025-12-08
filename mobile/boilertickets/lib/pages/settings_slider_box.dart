import 'package:boilertickets/api_handler.dart';
import 'package:flutter/material.dart';
import 'package:boilertickets/variables.dart';
import 'package:boilertickets/ui_variables.dart';
import 'dart:developer' as developer;
import 'package:boilertickets/ui_elements.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_dynamic_icon_plus/flutter_dynamic_icon_plus.dart';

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
              Text("Change App Color"),
              ColorPicker(
                pickerColor: UIVariables.buttonAccentColor,
                onColorChanged: (color) {
                  setState(() {
                  UIVariables.buttonAccentColorNotifier.value = color;
                });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void changeAppIcon(BuildContext context) {
    List<String> icons = ["chessboard", "logo", "owo"];
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(child: Column(children:
        [Text("Change App Icon"),
        SizedBox(height: 300, width: 300, child:
        ListView.builder(itemBuilder: (context, index) {
          return IconButton( onPressed: () => {
            FlutterDynamicIconPlus.setAlternateIconName(iconName: icons[index])
          }, icon: Image.asset("assets/images/${icons[index]}.png"), color: UIVariables.buttonAccentColor,);
        }, itemCount: icons.length,),)],
      ),);
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
            Text(
              "Settings",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: "Inter"),
              textAlign: TextAlign.left,
            ),
          Row(children: [
            Text("First Name: ", style: TextStyle(fontSize: 16, fontFamily: "Inter", fontWeight: FontWeight.bold),), 
            Text(Variables.firstName, style: TextStyle(fontSize: 16, fontFamily: "Inter"),)
          ]),
          Row(children: [Text("Last Name: ", style: TextStyle(fontSize: 16, fontFamily: "Inter", fontWeight: FontWeight.bold),), Text(Variables.lastName, style: TextStyle(fontSize: 16, fontFamily: "Inter"),)]),
          Row(children: [Text("Email: ", style: TextStyle(fontSize: 16, fontFamily: "Inter", fontWeight: FontWeight.bold),), Text(Variables.email, style: TextStyle(fontSize: 16, fontFamily: "Inter"),)]),
          Row(
            children: [
              Expanded(child: Text("Allow friends to see my events", style: TextStyle(fontSize: 16, fontFamily: "Inter"),)),
              Switch(
                value: Variables.allowFriendsToSeeEvents,
                activeTrackColor: UIVariables.buttonAccentColor,
                onChanged: (value) {
                  setState(() {
                    Variables.allowFriendsToSeeEvents = value;
                  });
                },
              ),
            ],
          ),
          Row(
            children: [
              Expanded(child: Text("Push Notifications", style: TextStyle(fontSize: 16, fontFamily: "Inter"),)),
              Switch(
                value: Variables.pushNotifications,
                activeTrackColor: UIVariables.buttonAccentColor,
                onChanged: (value) {
                  setState(() {
                    Variables.pushNotifications = value;
                  });
                },
              ),
            ],
          ),
          Row(
            children: [
              Expanded(child: Text("Notify about events nearby", style: TextStyle(fontSize: 16, fontFamily: "Inter"),)),
              Switch(
                value: Variables.notifyAboutEventsNearby,
                onChanged: (value) {
                  setState(() {
                    Variables.notifyAboutEventsNearby = value;
                  });
                },
                activeTrackColor: UIVariables.buttonAccentColor,
              ),
            ],
          ),
          Row(
            children: [
              Text("Select New Photo", style: TextStyle(fontSize: 16, fontFamily: "Inter"),),
              IconButton(
                onPressed: () => selectNewPhoto(),
                icon: Icon(Icons.add),
                color: UIVariables.buttonAccentColor,
              ),
            ],
          ),
          BoilerTicketsButton(
            text: "Change App Color",
            onPressed: () => changeColorScheme(context),
            bgColor: UIVariables.buttonAccentColor,
            textColor: UIVariables.buttonTextColor,
          ),
          BoilerTicketsButton(
            text: "Change App Icon",
            onPressed: () => changeAppIcon(context),
            bgColor: UIVariables.buttonAccentColor,
            textColor: UIVariables.buttonTextColor,
          ),
          BoilerTicketsButton(
            text: "Change Account Information",
            onPressed: () => changeAccountInformation(),
            bgColor: UIVariables.buttonAccentColor,
            textColor: UIVariables.buttonTextColor,
          ),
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
