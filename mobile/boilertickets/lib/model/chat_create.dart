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

class ChatCreate {
  /// Returns a new [ChatCreate] instance.
  ChatCreate({
    this.name,
    this.memberIds = const [],
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? name;

  List<String> memberIds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatCreate &&
    other.name == name &&
    deepEquality.equals(other.memberIds, memberIds);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name == null ? 0 : name!.hashCode) +
    (memberIds.hashCode);

  @override
  String toString() => 'ChatCreate[name=$name, memberIds=$memberIds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.name != null) {
      json[r'name'] = this.name;
    } else {
      json[r'name'] = null;
    }
      json[r'memberIds'] = this.memberIds;
    return json;
  }

  /// Returns a new [ChatCreate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatCreate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatCreate[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ChatCreate[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ChatCreate(
        name: mapValueOfType<String>(json, r'name'),
        memberIds: json[r'memberIds'] is Iterable
            ? (json[r'memberIds'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<ChatCreate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatCreate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatCreate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatCreate> mapFromJson(dynamic json) {
    final map = <String, ChatCreate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatCreate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatCreate-objects as value to a dart map
  static Map<String, List<ChatCreate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatCreate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatCreate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'memberIds',
  };
}

