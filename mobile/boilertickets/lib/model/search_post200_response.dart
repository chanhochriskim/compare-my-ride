//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars



import 'package:boilertickets/api.dart';
import 'package:boilertickets/model/event_summary.dart';
import 'package:boilertickets/model/search_post200_response_hosts_inner.dart';

class SearchPost200Response {
  /// Returns a new [SearchPost200Response] instance.
  SearchPost200Response({
    this.events = const [],
    this.hosts = const [],
    this.organizers = const [],
  });

  List<EventSummary> events;

  List<SearchPost200ResponseHostsInner> hosts;

  List<SearchPost200ResponseHostsInner> organizers;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SearchPost200Response &&
    deepEquality.equals(other.events, events) &&
    deepEquality.equals(other.hosts, hosts) &&
    deepEquality.equals(other.organizers, organizers);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (events.hashCode) +
    (hosts.hashCode) +
    (organizers.hashCode);

  @override
  String toString() => 'SearchPost200Response[events=$events, hosts=$hosts, organizers=$organizers]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'events'] = this.events;
      json[r'hosts'] = this.hosts;
      json[r'organizers'] = this.organizers;
    return json;
  }

  /// Returns a new [SearchPost200Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SearchPost200Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SearchPost200Response[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "SearchPost200Response[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return SearchPost200Response(
        events: EventSummary.listFromJson(json[r'events']),
        hosts: SearchPost200ResponseHostsInner.listFromJson(json[r'hosts']),
        organizers: SearchPost200ResponseHostsInner.listFromJson(json[r'organizers']),
      );
    }
    return null;
  }

  static List<SearchPost200Response> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SearchPost200Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SearchPost200Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SearchPost200Response> mapFromJson(dynamic json) {
    final map = <String, SearchPost200Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SearchPost200Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SearchPost200Response-objects as value to a dart map
  static Map<String, List<SearchPost200Response>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SearchPost200Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SearchPost200Response.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

