//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars



import 'package:boilertickets/api_helper.dart';

class FriendModify {
  /// Returns a new [FriendModify] instance.
  FriendModify({
    required this.userId,
    this.block,
  });

  String userId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? block;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FriendModify &&
    other.userId == userId &&
    other.block == block;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (block == null ? 0 : block!.hashCode);

  @override
  String toString() => 'FriendModify[userId=$userId, block=$block]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
    if (this.block != null) {
      json[r'block'] = this.block;
    } else {
      json[r'block'] = null;
    }
    return json;
  }

  /// Returns a new [FriendModify] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FriendModify? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FriendModify[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "FriendModify[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return FriendModify(
        userId: mapValueOfType<String>(json, r'userId')!,
        block: mapValueOfType<bool>(json, r'block'),
      );
    }
    return null;
  }

  static List<FriendModify> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FriendModify>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FriendModify.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FriendModify> mapFromJson(dynamic json) {
    final map = <String, FriendModify>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FriendModify.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FriendModify-objects as value to a dart map
  static Map<String, List<FriendModify>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FriendModify>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FriendModify.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
  };
}

