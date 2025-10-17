//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars



import 'package:boilertickets/api_helper.dart';

class ChatsChatIdMembersPostRequest {
  /// Returns a new [ChatsChatIdMembersPostRequest] instance.
  ChatsChatIdMembersPostRequest({
    required this.userId,
  });

  String userId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatsChatIdMembersPostRequest &&
    other.userId == userId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode);

  @override
  String toString() => 'ChatsChatIdMembersPostRequest[userId=$userId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
    return json;
  }

  /// Returns a new [ChatsChatIdMembersPostRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatsChatIdMembersPostRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatsChatIdMembersPostRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ChatsChatIdMembersPostRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ChatsChatIdMembersPostRequest(
        userId: mapValueOfType<String>(json, r'userId')!,
      );
    }
    return null;
  }

  static List<ChatsChatIdMembersPostRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatsChatIdMembersPostRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatsChatIdMembersPostRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatsChatIdMembersPostRequest> mapFromJson(dynamic json) {
    final map = <String, ChatsChatIdMembersPostRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatsChatIdMembersPostRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatsChatIdMembersPostRequest-objects as value to a dart map
  static Map<String, List<ChatsChatIdMembersPostRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatsChatIdMembersPostRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatsChatIdMembersPostRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
  };
}

