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

class UsersMePatchRequest {
  /// Returns a new [UsersMePatchRequest] instance.
  UsersMePatchRequest({
    this.username,
    this.profilePictureUrl,
    this.bio,
    this.password,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? username;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? profilePictureUrl;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? bio;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? password;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UsersMePatchRequest &&
    other.username == username &&
    other.profilePictureUrl == profilePictureUrl &&
    other.bio == bio &&
    other.password == password;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (username == null ? 0 : username!.hashCode) +
    (profilePictureUrl == null ? 0 : profilePictureUrl!.hashCode) +
    (bio == null ? 0 : bio!.hashCode) +
    (password == null ? 0 : password!.hashCode);

  @override
  String toString() => 'UsersMePatchRequest[username=$username, profilePictureUrl=$profilePictureUrl, bio=$bio, password=$password]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.username != null) {
      json[r'username'] = this.username;
    } else {
      json[r'username'] = null;
    }
    if (this.profilePictureUrl != null) {
      json[r'profilePictureUrl'] = this.profilePictureUrl;
    } else {
      json[r'profilePictureUrl'] = null;
    }
    if (this.bio != null) {
      json[r'bio'] = this.bio;
    } else {
      json[r'bio'] = null;
    }
    if (this.password != null) {
      json[r'password'] = this.password;
    } else {
      json[r'password'] = null;
    }
    return json;
  }

  /// Returns a new [UsersMePatchRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UsersMePatchRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "UsersMePatchRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "UsersMePatchRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return UsersMePatchRequest(
        username: mapValueOfType<String>(json, r'username'),
        profilePictureUrl: mapValueOfType<String>(json, r'profilePictureUrl'),
        bio: mapValueOfType<String>(json, r'bio'),
        password: mapValueOfType<String>(json, r'password'),
      );
    }
    return null;
  }

  static List<UsersMePatchRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UsersMePatchRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UsersMePatchRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UsersMePatchRequest> mapFromJson(dynamic json) {
    final map = <String, UsersMePatchRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UsersMePatchRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UsersMePatchRequest-objects as value to a dart map
  static Map<String, List<UsersMePatchRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UsersMePatchRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UsersMePatchRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

