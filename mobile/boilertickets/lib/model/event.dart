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
import 'package:boilertickets/model/event_create_external_offerings_inner.dart';
import 'package:boilertickets/model/location.dart';

class Event {
  /// Returns a new [Event] instance.
  Event({
    required this.name,
    required this.description,
    required this.dateTime,
    required this.location,
    required this.hostId,
    required this.organizerId,
    this.externalOfferings = const [],
  });

  String name;

  String description;

  DateTime dateTime;

  Location location;

  String hostId;

  String organizerId;

  List<EventCreateExternalOfferingsInner> externalOfferings;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Event &&
    other.name == name &&
    other.description == description &&
    other.dateTime == dateTime &&
    other.location == location &&
    other.hostId == hostId &&
    other.organizerId == organizerId &&
    deepEquality.equals(other.externalOfferings, externalOfferings);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (description.hashCode) +
    (dateTime.hashCode) +
    (location.hashCode) +
    (hostId.hashCode) +
    (organizerId.hashCode) +
    (externalOfferings.hashCode);

  @override
  String toString() => 'Event[name=$name, description=$description, dateTime=$dateTime, location=$location, hostId=$hostId, organizerId=$organizerId, externalOfferings=$externalOfferings]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
      json[r'description'] = this.description;
      json[r'dateTime'] = this.dateTime.toUtc().toIso8601String();
      json[r'location'] = this.location;
      json[r'hostId'] = this.hostId;
      json[r'organizerId'] = this.organizerId;
      json[r'externalOfferings'] = this.externalOfferings;
    return json;
  }

  /// Returns a new [Event] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Event? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Event[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Event[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Event(
        name: mapValueOfType<String>(json, r'name')!,
        description: mapValueOfType<String>(json, r'description')!,
        dateTime: mapDateTime(json, r'dateTime', r'')!,
        location: Location.fromJson(json[r'location'])!,
        hostId: mapValueOfType<String>(json, r'hostId')!,
        organizerId: mapValueOfType<String>(json, r'organizerId')!,
        externalOfferings: EventCreateExternalOfferingsInner.listFromJson(json[r'externalOfferings']),
      );
    }
    return null;
  }

  static List<Event> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Event>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Event.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Event> mapFromJson(dynamic json) {
    final map = <String, Event>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Event.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Event-objects as value to a dart map
  static Map<String, List<Event>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Event>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Event.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'description',
    'dateTime',
    'location',
    'hostId',
    'organizerId',
  };
}

