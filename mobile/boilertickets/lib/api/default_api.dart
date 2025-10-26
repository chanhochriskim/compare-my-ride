//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class DefaultApi {
  DefaultApi([ApiClient? apiClient])
      : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Authenticate and receive session token
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [AuthRequest] authRequest (required):
  Future<Response> loginPostWithHttpInfo(
    AuthRequest authRequest,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/auth/login';

    // ignore: prefer_final_locals
    Object? postBody = authRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Authenticate and receive session token
  ///
  /// Parameters:
  ///
  /// * [AuthRequest] authRequest (required):
  Future<AuthResponse?> loginPost(
    AuthRequest authRequest,
  ) async {
    final response = await loginPostWithHttpInfo(
      authRequest,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await decodeBodyBytes(response),
        'AuthResponse',
      ) as AuthResponse;
    }
    return null;
  }

  /// Return the current user's identifier as a string
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> meGetAuthWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/me';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Return the current user's identifier as a string
  Future<String?> meGetAuth() async {
    final response = await meGetAuthWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await decodeBodyBytes(response),
        'String',
      ) as String;
    }
    return null;
  }

  /// Register a new user
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [UserCreate] userCreate (required):
  Future<Response> registerPostWithHttpInfo(
    UserCreate userCreate,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/auth/register';

    // ignore: prefer_final_locals
    Object? postBody = userCreate;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Register a new user
  ///
  /// Parameters:
  ///
  /// * [UserCreate] userCreate (required):
  Future<bool> registerPost(
    UserCreate userCreate,
  ) async {
    final response = await registerPostWithHttpInfo(
      userCreate,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.

    if (response.statusCode < HttpStatus.badRequest) {
      return true;
    }
    return false;
  }


  /// Register a new user via google auth
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [UserCreate] userCreate (required):
  Future<Response> registerWithGooglePostWithHttpInfo(UserCreate userCreate,) async {
    // ignore: prefer_const_declarations
    final path = r'/registerWithGoogle';

    // ignore: prefer_final_locals
    Object? postBody = userCreate;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Register a new user via google auth
  ///
  /// Parameters:
  ///
  /// * [UserCreate] userCreate (required):
  Future<void> registerWithGooglePost(UserCreate userCreate,) async {
    final response = await registerWithGooglePostWithHttpInfo(userCreate,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
  }

  Future<List<EventDTO>?> attendingGet() async {
    final response = await friendsAttendingGetWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      final responseBody = await decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<EventDTO>')
              as List)
          .cast<EventDTO>()
          .toList(growable: false);
    }
    return null;
  }

  /// RSVP to an event
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [AttendingPostRequest] attendingPostRequest (required):
  Future<Response> attendingPostWithHttpInfo(
    AttendingPostRequest attendingPostRequest,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/attending';

    // ignore: prefer_final_locals
    Object? postBody = attendingPostRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// RSVP to an event
  ///
  /// Parameters:
  ///
  /// * [AttendingPostRequest] attendingPostRequest (required):
  Future<void> attendingPost(
    AttendingPostRequest attendingPostRequest,
  ) async {
    final response = await attendingPostWithHttpInfo(
      attendingPostRequest,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
  }

  /// Cancel/delete event
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] eventId (required):
  Future<Response> eventIdDeleteWithHttpInfo(
    String eventId,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/{eventId}'.replaceAll('{eventId}', eventId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Cancel/delete event
  ///
  /// Parameters:
  ///
  /// * [String] eventId (required):
  Future<void> eventIdDelete(
    String eventId,
  ) async {
    final response = await eventIdDeleteWithHttpInfo(
      eventId,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
  }

  /// Get event
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] eventId (required):
  Future<Response> eventIdGetWithHttpInfo(
    String eventId,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/{eventId}'.replaceAll('{eventId}', eventId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get event
  ///
  /// Parameters:
  ///
  /// * [String] eventId (required):
  Future<EventDTO?> eventIdGet(
    String eventId,
  ) async {
    final response = await eventIdGetWithHttpInfo(
      eventId,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await decodeBodyBytes(response),
        'EventDTO',
      ) as EventDTO;
    }
    return null;
  }

  /// Update event (owner/authorized)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] eventId (required):
  ///
  /// * [EventCreate] eventCreate:
  Future<Response> eventIdPatchWithHttpInfo(
    String eventId, {
    EventCreate? eventCreate,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/{eventId}'.replaceAll('{eventId}', eventId);

    // ignore: prefer_final_locals
    Object? postBody = eventCreate;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'PATCH',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Update event (owner/authorized)
  ///
  /// Parameters:
  ///
  /// * [String] eventId (required):
  ///
  /// * [EventCreate] eventCreate:
  Future<void> eventIdPatch(
    String eventId, {
    EventCreate? eventCreate,
  }) async {
    final response = await eventIdPatchWithHttpInfo(
      eventId,
      eventCreate: eventCreate,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
  }

  /// Get events a specific friend is hosting
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] friendId (required):
  Future<Response> friendsAttendingFriendIdGetWithHttpInfo(
    String friendId,
  ) async {
    // ignore: prefer_const_declarations
    final path =
        r'/friends/attending/{friendId}'.replaceAll('{friendId}', friendId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get events a specific friend is hosting
  ///
  /// Parameters:
  ///
  /// * [String] friendId (required):
  Future<List<EventDTO>?> friendsAttendingFriendIdGet(
    String friendId,
  ) async {
    final response = await friendsAttendingFriendIdGetWithHttpInfo(
      friendId,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      final responseBody = await decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<EventDTO>')
              as List)
          .cast<EventDTO>()
          .toList(growable: false);
    }
    return null;
  }

  /// Get events your friends are attending
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> friendsAttendingGetWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/friends/attending';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get events your friends are attending
  Future<List<EventDTO>?> friendsAttendingGet() async {
    final response = await friendsAttendingGetWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      final responseBody = await decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<EventDTO>')
              as List)
          .cast<EventDTO>()
          .toList(growable: false);
    }
    return null;
  }

  /// Get events your friends are hosting
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> friendsGetWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/friends';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get events your friends are hosting
  Future<List<EventDTO>?> friendsGet() async {
    final response = await friendsGetWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      final responseBody = await decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<EventDTO>')
              as List)
          .cast<EventDTO>()
          .toList(growable: false);
    }
    return null;
  }

  /// List/search events via query params
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] name:
  ///
  /// * [double] lat:
  ///
  /// * [double] lon:
  ///
  /// * [int] radiusMeters:
  ///
  /// * [DateTime] startDate:
  ///
  /// * [DateTime] endDate:
  Future<Response> rootGetWithHttpInfo({
    String? name,
    double? lat,
    double? lon,
    int? radiusMeters,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/events/';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParamList = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (name != null) {
      queryParamList.addAll(queryParams('', 'name', name));
    }
    if (lat != null) {
      queryParamList.addAll(queryParams('', 'lat', lat));
    }
    if (lon != null) {
      queryParamList.addAll(queryParams('', 'lon', lon));
    }
    if (radiusMeters != null) {
      queryParamList.addAll(queryParams('', 'radiusMeters', radiusMeters));
    }
    if (startDate != null) {
      queryParamList.addAll(queryParams('', 'startDate', startDate));
    }
    if (endDate != null) {
      queryParamList.addAll(queryParams('', 'endDate', endDate));
    }

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParamList,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// List/search events via query params
  ///
  /// Parameters:
  ///
  /// * [String] name:
  ///
  /// * [double] lat:
  ///
  /// * [double] lon:
  ///
  /// * [int] radiusMeters:
  ///
  /// * [DateTime] startDate:
  ///
  /// * [DateTime] endDate:
  Future<List<EventDTO>?> rootGet({
    String? name,
    double? lat,
    double? lon,
    int? radiusMeters,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final response = await rootGetWithHttpInfo(
      name: name,
      lat: lat,
      lon: lon,
      radiusMeters: radiusMeters,
      startDate: startDate,
      endDate: endDate,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      final responseBody = await decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<EventDTO>')
              as List)
          .cast<EventDTO>()
          .toList(growable: false);
    }
    return null;
  }

  /// Create an event
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [EventCreate] eventCreate (required):
  Future<Response> rootPostWithHttpInfo(
    EventCreate eventCreate,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/';

    // ignore: prefer_final_locals
    Object? postBody = eventCreate;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Create an event
  ///
  /// Parameters:
  ///
  /// * [EventCreate] eventCreate (required):
  Future<EventDTO?> rootPost(
    EventCreate eventCreate,
  ) async {
    final response = await rootPostWithHttpInfo(
      eventCreate,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await decodeBodyBytes(response),
        'EventDTO',
      ) as EventDTO;
    }
    return null;
  }

  /// Change user account information (email, name, etc.)
  ///
  /// Allows the user to update their account information such as email, first name, and last name. (POST request --> sending new data to modify info)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [MeChangeAccountPostRequest] meChangeAccountPostRequest (required):
  Future<Response> meChangeAccountPostWithHttpInfo(
    MeChangeAccountPostRequest meChangeAccountPostRequest,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/me/change-account';

    // ignore: prefer_final_locals
    Object? postBody = meChangeAccountPostRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Change user account information (email, name, etc.)
  ///
  /// Allows the user to update their account information such as email, first name, and last name. (POST request --> sending new data to modify info)
  ///
  /// Parameters:
  ///
  /// * [MeChangeAccountPostRequest] meChangeAccountPostRequest (required):
  Future<String?> meChangeAccountPost(
    MeChangeAccountPostRequest meChangeAccountPostRequest,
  ) async {
    final response = await meChangeAccountPostWithHttpInfo(
      meChangeAccountPostRequest,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await decodeBodyBytes(response),
        'String',
      ) as String;
    }
    return null;
  }

  /// Remove or block friend
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [FriendModify] friendModify:
  Future<Response> meFriendsDeleteWithHttpInfo({
    FriendModify? friendModify,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/me/friends';

    // ignore: prefer_final_locals
    Object? postBody = friendModify;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Remove or block friend
  ///
  /// Parameters:
  ///
  /// * [FriendModify] friendModify:
  Future<void> meFriendsDelete({
    FriendModify? friendModify,
  }) async {
    final response = await meFriendsDeleteWithHttpInfo(
      friendModify: friendModify,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
  }

  /// List friends
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> meFriendsGetWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/me/friends';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// List friends
  Future<List<UserProfile>?> meFriendsGet() async {
    final response = await meFriendsGetWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      final responseBody = await decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(
              responseBody, 'List<UserProfile>') as List)
          .cast<UserProfile>()
          .toList(growable: false);
    }
    return null;
  }

  /// Send friend request (by email)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [FriendRequest] friendRequest (required):
  Future<Response> meFriendsPostWithHttpInfo(
    FriendRequest friendRequest,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/me/friends';

    // ignore: prefer_final_locals
    Object? postBody = friendRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Send friend request (by email)
  ///
  /// Parameters:
  ///
  /// * [FriendRequest] friendRequest (required):
  Future<void> meFriendsPost(
    FriendRequest friendRequest,
  ) async {
    final response = await meFriendsPostWithHttpInfo(
      friendRequest,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
  }

  /// Get current user's profile
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> meGetWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/me';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get current user's profile
  Future<UserProfile?> meGet() async {
    final response = await meGetWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await decodeBodyBytes(response),
        'UserProfile',
      ) as UserProfile;
    }
    return null;
  }

  /// Update profile
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [MePatchRequest] mePatchRequest:
  Future<Response> mePatchWithHttpInfo({
    MePatchRequest? mePatchRequest,
  }) async {
    // ignore: prefer_const_declarations
    final path = r'/me';

    // ignore: prefer_final_locals
    Object? postBody = mePatchRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'PATCH',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Update profile
  ///
  /// Parameters:
  ///
  /// * [MePatchRequest] mePatchRequest:
  Future<UserProfile?> mePatch({
    MePatchRequest? mePatchRequest,
  }) async {
    final response = await mePatchWithHttpInfo(
      mePatchRequest: mePatchRequest,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await decodeBodyBytes(response),
        'UserProfile',
      ) as UserProfile;
    }
    return null;
  }

  /// Get saved searches
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> meSearchesGetWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/me/searches';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get saved searches
  Future<List<SearchFilters>?> meSearchesGet() async {
    final response = await meSearchesGetWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty &&
        response.statusCode != HttpStatus.noContent) {
      final responseBody = await decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(
              responseBody, 'List<SearchFilters>') as List)
          .cast<SearchFilters>()
          .toList(growable: false);
    }
    return null;
  }

  /// Save a search entry
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [SearchFilters] searchFilters (required):
  Future<Response> meSearchesPostWithHttpInfo(
    SearchFilters searchFilters,
  ) async {
    // ignore: prefer_const_declarations
    final path = r'/me/searches';

    // ignore: prefer_final_locals
    Object? postBody = searchFilters;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Save a search entry
  ///
  /// Parameters:
  ///
  /// * [SearchFilters] searchFilters (required):
  Future<void> meSearchesPost(
    SearchFilters searchFilters,
  ) async {
    final response = await meSearchesPostWithHttpInfo(
      searchFilters,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
  }

Future<Response> notificationsGetWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/notifications';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get all notifications for the user
  Future<List<Notification>?> notificationsGet() async {
    final response = await notificationsGetWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<Notification>') as List)
        .cast<Notification>()
        .toList(growable: false);

    }
    return null;
  }

  /// Delete a notification
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] notificationId (required):
  Future<Response> notificationsNotificationIdDeleteWithHttpInfo(String notificationId,) async {
    // ignore: prefer_const_declarations
    final path = r'/notifications/{notificationId}'
      .replaceAll('{notificationId}', notificationId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Delete a notification
  ///
  /// Parameters:
  ///
  /// * [String] notificationId (required):
  Future<void> notificationsNotificationIdDelete(String notificationId,) async {
    final response = await notificationsNotificationIdDeleteWithHttpInfo(notificationId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
  }

  /// Get a specific notification
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] notificationId (required):
  Future<Response> notificationsNotificationIdGetWithHttpInfo(String notificationId,) async {
    // ignore: prefer_const_declarations
    final path = r'/notifications/{notificationId}'
      .replaceAll('{notificationId}', notificationId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get a specific notification
  ///
  /// Parameters:
  ///
  /// * [String] notificationId (required):
  Future<Notification?> notificationsNotificationIdGet(String notificationId,) async {
    final response = await notificationsNotificationIdGetWithHttpInfo(notificationId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await decodeBodyBytes(response), 'Notification',) as Notification;
    
    }
    return null;
  }

  /// Update a notification
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] notificationId (required):
  ///
  /// * [NotificationInput] notificationInput (required):
  Future<Response> notificationsNotificationIdPutWithHttpInfo(String notificationId, NotificationInput notificationInput,) async {
    // ignore: prefer_const_declarations
    final path = r'/notifications/{notificationId}'
      .replaceAll('{notificationId}', notificationId);

    // ignore: prefer_final_locals
    Object? postBody = notificationInput;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Update a notification
  ///
  /// Parameters:
  ///
  /// * [String] notificationId (required):
  ///
  /// * [NotificationInput] notificationInput (required):
  Future<void> notificationsNotificationIdPut(String notificationId, NotificationInput notificationInput,) async {
    final response = await notificationsNotificationIdPutWithHttpInfo(notificationId, notificationInput,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
  }

  /// Create a new notification
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [NotificationInput] notificationInput (required):
  Future<Response> notificationsPostWithHttpInfo(NotificationInput notificationInput,) async {
    // ignore: prefer_const_declarations
    final path = r'/notifications';

    // ignore: prefer_final_locals
    Object? postBody = notificationInput;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Create a new notification
  ///
  /// Parameters:
  ///
  /// * [NotificationInput] notificationInput (required):
  Future<void> notificationsPost(NotificationInput notificationInput,) async {
    final response = await notificationsPostWithHttpInfo(notificationInput,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
  }

  /// Create a new notification for an event reminder
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] eventId (required):
  Future<Response> remindMePostWithHttpInfo(String eventId,) async {
    // ignore: prefer_const_declarations
    final path = r'/remind-me';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParamsList = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParamsList.addAll(queryParams('', 'eventId', eventId));

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParamsList,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Create a new notification for an event reminder
  ///
  /// Parameters:
  ///
  /// * [String] eventId (required):
  Future<void> remindMePost(String eventId,) async {
    final response = await remindMePostWithHttpInfo(eventId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await decodeBodyBytes(response));
    }
  }
}
