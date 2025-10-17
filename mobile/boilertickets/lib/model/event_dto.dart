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

class EventDTO {
  /// Returns a new [EventDTO] instance.
  EventDTO({
    this.eventId,
    required this.name,
    required this.description,
    required this.dateTime,
    required this.location,
    required this.hostId,
    required this.organizerId,
    this.private,
    this.internalTicketCount,
    this.internalOfferings = const [],
    this.externalOfferings = const [],
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? eventId;

  String name;

  String description;

  DateTime dateTime;

  Location location;

  String hostId;

  String organizerId;

  /// Whether the event is private (invite-only) or public
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? private;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? internalTicketCount;

  List<InternalTicketOffering> internalOfferings;

  List<ExternalTicketOffering> externalOfferings;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EventDTO &&
    other.eventId == eventId &&
    other.name == name &&
    other.description == description &&
    other.dateTime == dateTime &&
    other.location == location &&
    other.hostId == hostId &&
    other.organizerId == organizerId &&
    other.private == private &&
    other.internalTicketCount == internalTicketCount &&
    deepEquality.equals(other.internalOfferings, internalOfferings) &&
    deepEquality.equals(other.externalOfferings, externalOfferings);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (eventId == null ? 0 : eventId!.hashCode) +
    (name.hashCode) +
    (description.hashCode) +
    (dateTime.hashCode) +
    (location.hashCode) +
    (hostId.hashCode) +
    (organizerId.hashCode) +
    (private == null ? 0 : private!.hashCode) +
    (internalTicketCount == null ? 0 : internalTicketCount!.hashCode) +
    (internalOfferings.hashCode) +
    (externalOfferings.hashCode);

  @override
  String toString() => 'EventDTO[eventId=$eventId, name=$name, description=$description, dateTime=$dateTime, location=$location, hostId=$hostId, organizerId=$organizerId, private=$private, internalTicketCount=$internalTicketCount, internalOfferings=$internalOfferings, externalOfferings=$externalOfferings]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.eventId != null) {
      json[r'eventId'] = this.eventId;
    } else {
      json[r'eventId'] = null;
    }
      json[r'name'] = this.name;
      json[r'description'] = this.description;
      json[r'dateTime'] = this.dateTime.toUtc().toIso8601String();
      json[r'location'] = this.location;
      json[r'hostId'] = this.hostId;
      json[r'organizerId'] = this.organizerId;
    if (this.private != null) {
      json[r'private'] = this.private;
    } else {
      json[r'private'] = null;
    }
    if (this.internalTicketCount != null) {
      json[r'internalTicketCount'] = this.internalTicketCount;
    } else {
      json[r'internalTicketCount'] = null;
    }
      json[r'internalOfferings'] = this.internalOfferings;
      json[r'externalOfferings'] = this.externalOfferings;
    return json;
  }

  /// Returns a new [EventDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EventDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EventDTO[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "EventDTO[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return EventDTO(
        eventId: mapValueOfType<String>(json, r'eventId'),
        name: mapValueOfType<String>(json, r'name')!,
        description: mapValueOfType<String>(json, r'description')!,
        dateTime: mapDateTime(json, r'dateTime', r'')!,
        location: Location.fromJson(json[r'location'])!,
        hostId: mapValueOfType<String>(json, r'hostId')!,
        organizerId: mapValueOfType<String>(json, r'organizerId')!,
        private: mapValueOfType<bool>(json, r'private'),
        internalTicketCount: mapValueOfType<int>(json, r'internalTicketCount'),
        internalOfferings: InternalTicketOffering.listFromJson(json[r'internalOfferings']),
        externalOfferings: ExternalTicketOffering.listFromJson(json[r'externalOfferings']),
      );
    }
    return null;
  }

  static List<EventDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EventDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EventDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EventDTO> mapFromJson(dynamic json) {
    final map = <String, EventDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EventDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EventDTO-objects as value to a dart map
  static Map<String, List<EventDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EventDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EventDTO.listFromJson(entry.value, growable: growable,);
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

