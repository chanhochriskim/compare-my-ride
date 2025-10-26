//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

library openapi.api;

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

part 'api_client.dart';
part 'api_helper.dart';
part 'api_exception.dart';
part 'auth/authentication.dart';
part 'auth/api_key_auth.dart';
part 'auth/oauth.dart';
part 'auth/http_basic_auth.dart';
part 'auth/http_bearer_auth.dart';

part 'api/default_api.dart';

part 'model/attending_post_request.dart';
part 'model/auth_request.dart';
part 'model/auth_response.dart';
part 'model/chat.dart';
part 'model/chat_create.dart';
part 'model/chats_chat_id_members_delete_request.dart';
part 'model/chats_chat_id_members_post_request.dart';
part 'model/event.dart';
part 'model/event_create.dart';
part 'model/event_create_external_offerings_inner.dart';
part 'model/event_create_payload.dart';
part 'model/event_create_payload_external_offerings_inner.dart';
part 'model/event_dto.dart';
part 'model/event_summary.dart';
part 'model/external_ticket_offering.dart';
part 'model/friend_modify.dart';
part 'model/friend_request.dart';
part 'model/ingest_events_post_request.dart';
part 'model/internal_ticket_offering.dart';
part 'model/location.dart';
part 'model/message.dart';
part 'model/message_create.dart';
part 'model/notification.dart';
part 'model/notification_input.dart';
part 'model/recommendation.dart';
part 'model/search_filters.dart';
part 'model/search_filters_location.dart';
part 'model/search_post200_response.dart';
part 'model/search_post200_response_hosts_inner.dart';
part 'model/ticket.dart';
part 'model/ticket_create.dart';
part 'model/ticket_transfer.dart';
part 'model/ticket_validate.dart';
part 'model/user_create.dart';
part 'model/user_profile.dart';
part 'model/me_change_account_post_request.dart';
part 'model/me_patch_request.dart';
part 'model/users_me_change_account_post_request.dart';
part 'model/users_me_patch_request.dart';


/// An [ApiClient] instance that uses the default values obtained from
/// the OpenAPI specification file.
var defaultApiClient = ApiClient();

const _delimiters = {'csv': ',', 'ssv': ' ', 'tsv': '\t', 'pipes': '|'};
const _dateEpochMarker = 'epoch';
const _deepEquality = DeepCollectionEquality();
final _dateFormatter = DateFormat('yyyy-MM-dd');
final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

bool _isEpochMarker(String? pattern) => pattern == _dateEpochMarker || pattern == '/$_dateEpochMarker/';

