//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars



import 'package:boilertickets/api.dart';
import 'package:boilertickets/api_helper.dart';
import 'package:boilertickets/model/event_create_payload_external_offerings_inner.dart';
import 'package:boilertickets/model/location.dart';

class EventCreatePayload {
  /// Returns a new [EventCreatePayload] instance.
  EventCreatePayload({
    required this.name,
    this.description,
    required this.dateTime,
    this.location,
    this.hostName,
    this.organizerName,
    this.externalOfferings = const [],
  });

  String name;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? description;

  DateTime dateTime;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  Location? location;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? hostName;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? organizerName;

  List<EventCreatePayloadExternalOfferingsInner> externalOfferings;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EventCreatePayload &&
    other.name == name &&
    other.description == description &&
    other.dateTime == dateTime &&
    other.location == location &&
    other.hostName == hostName &&
    other.organizerName == organizerName &&
    deepEquality.equals(other.externalOfferings, externalOfferings);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (dateTime.hashCode) +
    (location == null ? 0 : location!.hashCode) +
    (hostName == null ? 0 : hostName!.hashCode) +
    (organizerName == null ? 0 : organizerName!.hashCode) +
    (externalOfferings.hashCode);

  @override
  String toString() => 'EventCreatePayload[name=$name, description=$description, dateTime=$dateTime, location=$location, hostName=$hostName, organizerName=$organizerName, externalOfferings=$externalOfferings]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
      json[r'dateTime'] = this.dateTime.toUtc().toIso8601String();
    if (this.location != null) {
      json[r'location'] = this.location;
    } else {
      json[r'location'] = null;
    }
    if (this.hostName != null) {
      json[r'hostName'] = this.hostName;
    } else {
      json[r'hostName'] = null;
    }
    if (this.organizerName != null) {
      json[r'organizerName'] = this.organizerName;
    } else {
      json[r'organizerName'] = null;
    }
      json[r'externalOfferings'] = this.externalOfferings;
    return json;
  }

  /// Returns a new [EventCreatePayload] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EventCreatePayload? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EventCreatePayload[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "EventCreatePayload[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return EventCreatePayload(
        name: mapValueOfType<String>(json, r'name')!,
        description: mapValueOfType<String>(json, r'description'),
        dateTime: mapDateTime(json, r'dateTime', r'')!,
        location: Location.fromJson(json[r'location']),
        hostName: mapValueOfType<String>(json, r'hostName'),
        organizerName: mapValueOfType<String>(json, r'organizerName'),
        externalOfferings: EventCreatePayloadExternalOfferingsInner.listFromJson(json[r'externalOfferings']),
      );
    }
    return null;
  }

  static List<EventCreatePayload> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EventCreatePayload>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EventCreatePayload.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EventCreatePayload> mapFromJson(dynamic json) {
    final map = <String, EventCreatePayload>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EventCreatePayload.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EventCreatePayload-objects as value to a dart map
  static Map<String, List<EventCreatePayload>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EventCreatePayload>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EventCreatePayload.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'dateTime',
  };
}

