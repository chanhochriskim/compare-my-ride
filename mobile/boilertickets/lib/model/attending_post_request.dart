//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars





import 'package:boilertickets/api_helper.dart';

class AttendingPostRequest {
  /// Returns a new [AttendingPostRequest] instance.
  AttendingPostRequest({
    this.eventId,
    this.attending,
    this.message,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? eventId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? attending;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? message;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AttendingPostRequest &&
    other.eventId == eventId &&
    other.attending == attending &&
    other.message == message;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (eventId == null ? 0 : eventId!.hashCode) +
    (attending == null ? 0 : attending!.hashCode) +
    (message == null ? 0 : message!.hashCode);

  @override
  String toString() => 'AttendingPostRequest[eventId=$eventId, attending=$attending, message=$message]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.eventId != null) {
      json[r'eventId'] = this.eventId;
    } else {
      json[r'eventId'] = null;
    }
    if (this.attending != null) {
      json[r'attending'] = this.attending;
    } else {
      json[r'attending'] = null;
    }
    if (this.message != null) {
      json[r'message'] = this.message;
    } else {
      json[r'message'] = null;
    }
    return json;
  }

  /// Returns a new [AttendingPostRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AttendingPostRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AttendingPostRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "AttendingPostRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return AttendingPostRequest(
        eventId: mapValueOfType<String>(json, r'eventId'),
        attending: mapValueOfType<bool>(json, r'attending'),
        message: mapValueOfType<String>(json, r'message'),
      );
    }
    return null;
  }

  static List<AttendingPostRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AttendingPostRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AttendingPostRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AttendingPostRequest> mapFromJson(dynamic json) {
    final map = <String, AttendingPostRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AttendingPostRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AttendingPostRequest-objects as value to a dart map
  static Map<String, List<AttendingPostRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AttendingPostRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AttendingPostRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

