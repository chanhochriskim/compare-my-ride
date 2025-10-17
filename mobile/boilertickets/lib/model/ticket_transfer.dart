//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars



import 'package:boilertickets/api_helper.dart';

class TicketTransfer {
  /// Returns a new [TicketTransfer] instance.
  TicketTransfer({
    required this.toUserId,
  });

  String toUserId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TicketTransfer &&
    other.toUserId == toUserId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (toUserId.hashCode);

  @override
  String toString() => 'TicketTransfer[toUserId=$toUserId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'toUserId'] = this.toUserId;
    return json;
  }

  /// Returns a new [TicketTransfer] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TicketTransfer? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "TicketTransfer[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "TicketTransfer[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return TicketTransfer(
        toUserId: mapValueOfType<String>(json, r'toUserId')!,
      );
    }
    return null;
  }

  static List<TicketTransfer> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TicketTransfer>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TicketTransfer.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TicketTransfer> mapFromJson(dynamic json) {
    final map = <String, TicketTransfer>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TicketTransfer.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TicketTransfer-objects as value to a dart map
  static Map<String, List<TicketTransfer>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TicketTransfer>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TicketTransfer.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'toUserId',
  };
}

