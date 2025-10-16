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
import 'package:boilertickets/model/external_ticket_offering.dart';
import 'package:boilertickets/model/internal_ticket_offering.dart';
import 'package:boilertickets/model/location.dart';

class EventCreate {
  /// Returns a new [EventCreate] instance.
  EventCreate({
    required this.name,
    this.description,
    required this.private,
    required this.dateTime,
    this.location,
    this.hostId,
    this.organizerId,
    this.externalOfferings = const [],
    this.internalOfferings = const [],
  });

  String name;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? description;

  /// Whether the event is private (invite-only) or public
  bool private;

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
  String? hostId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? organizerId;

  List<ExternalTicketOffering> externalOfferings;

  List<InternalTicketOffering> internalOfferings;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EventCreate &&
    other.name == name &&
    other.description == description &&
    other.private == private &&
    other.dateTime == dateTime &&
    other.location == location &&
    other.hostId == hostId &&
    other.organizerId == organizerId &&
    deepEquality.equals(other.externalOfferings, externalOfferings) &&
    deepEquality.equals(other.internalOfferings, internalOfferings);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (private.hashCode) +
    (dateTime.hashCode) +
    (location == null ? 0 : location!.hashCode) +
    (hostId == null ? 0 : hostId!.hashCode) +
    (organizerId == null ? 0 : organizerId!.hashCode) +
    (externalOfferings.hashCode) +
    (internalOfferings.hashCode);

  @override
  String toString() => 'EventCreate[name=$name, description=$description, private=$private, dateTime=$dateTime, location=$location, hostId=$hostId, organizerId=$organizerId, externalOfferings=$externalOfferings, internalOfferings=$internalOfferings]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
      json[r'private'] = this.private;
      json[r'dateTime'] = this.dateTime.toUtc().toIso8601String();
    if (this.location != null) {
      json[r'location'] = this.location;
    } else {
      json[r'location'] = null;
    }
    if (this.hostId != null) {
      json[r'hostId'] = this.hostId;
    } else {
      json[r'hostId'] = null;
    }
    if (this.organizerId != null) {
      json[r'organizerId'] = this.organizerId;
    } else {
      json[r'organizerId'] = null;
    }
      json[r'externalOfferings'] = this.externalOfferings;
      json[r'internalOfferings'] = this.internalOfferings;
    return json;
  }

  /// Returns a new [EventCreate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EventCreate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EventCreate[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "EventCreate[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return EventCreate(
        name: mapValueOfType<String>(json, r'name')!,
        description: mapValueOfType<String>(json, r'description'),
        private: mapValueOfType<bool>(json, r'private')!,
        dateTime: mapDateTime(json, r'dateTime', r'')!,
        location: Location.fromJson(json[r'location']),
        hostId: mapValueOfType<String>(json, r'hostId'),
        organizerId: mapValueOfType<String>(json, r'organizerId'),
        externalOfferings: ExternalTicketOffering.listFromJson(json[r'externalOfferings']),
        internalOfferings: InternalTicketOffering.listFromJson(json[r'internalOfferings']),
      );
    }
    return null;
  }

  static List<EventCreate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EventCreate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EventCreate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EventCreate> mapFromJson(dynamic json) {
    final map = <String, EventCreate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EventCreate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EventCreate-objects as value to a dart map
  static Map<String, List<EventCreate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EventCreate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EventCreate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'private',
    'dateTime',
  };
}

