// Openapi Generator last run: : 2025-12-05T01:10:20.140025
// Openapi Generator last run: : 2025-12-04T14:01:14.458925
import 'package:auth_api/auth_api.dart' as AuthApi;
import 'package:chats_api/chats_api.dart' as ChatsApi;
import 'package:events_api/events_api.dart' as EventsApi;
import 'package:history_api/history_api.dart' as HistoryApi;
import 'package:notifications_api/notifications_api.dart' as NotificationsApi;
import 'package:social_api/social_api.dart' as SocialApi;
import 'package:tickets_api/tickets_api.dart' as TicketsApi;
import 'package:contacts_api/contacts_api.dart' as ContactsApi;
import 'package:recommendations_api/recommendations_api.dart' as RecommendationsApi;
import 'package:qna_api/qna_api.dart' as QnaApi;
import 'package:openapi_generator_annotations/openapi_generator_annotations.dart';
import 'package:dio/dio.dart';

String? authToken;

class ApiHandler {
  AuthApi.AuthApi AuthApiHandle;
  ChatsApi.ChatsApi ChatsApiHandle;
  EventsApi.EventsApi EventsApiHandle;
  HistoryApi.HistoryApi HistoryApiHandle;
  NotificationsApi.NotificationsApi NotificationsApiHandle;
  SocialApi.SocialApi SocialApiHandle;
  TicketsApi.TicketsApi TicketsApiHandle;
  ContactsApi.ContactsApi ContactsApiHandle;
  RecommendationsApi.RecommendationsApi RecommendationsApiHandle;
  QnaApi.QnaApi QnaApiHandle;

  final String apiUrl;

  static ApiHandler? instance;

  ApiHandler(apiUrl)
    : apiUrl = apiUrl,
      ContactsApiHandle = ContactsApi.ContactsApi(
        dio: null,
        serializers: null,
        basePathOverride: apiUrl,
        interceptors: null,
      ),
      AuthApiHandle = AuthApi.AuthApi(
        dio: Dio(
          BaseOptions(
            connectTimeout: Duration(minutes: 1),
            baseUrl: apiUrl + '/auth',
          ),
        ),
        serializers: null,
        basePathOverride: apiUrl + '/auth',
        interceptors: null,
      ),
      ChatsApiHandle = ChatsApi.ChatsApi(
        dio: Dio(
          BaseOptions(connectTimeout: Duration(minutes: 1), baseUrl: apiUrl),
        ),

        serializers: null,
        basePathOverride: apiUrl,
        interceptors: null,
      ),
      EventsApiHandle = EventsApi.EventsApi(
        dio: Dio(
          BaseOptions(
            connectTimeout: Duration(minutes: 1),
            baseUrl: apiUrl + '/events',
          ),
        ),

        serializers: null,
        basePathOverride: apiUrl + '/events',
        interceptors: null,
      ),
      HistoryApiHandle = HistoryApi.HistoryApi(
        dio: null,
        serializers: null,
        basePathOverride: apiUrl + '/history',
        interceptors: null,
      ),
      NotificationsApiHandle = NotificationsApi.NotificationsApi(
        dio: Dio(
          BaseOptions(connectTimeout: Duration(minutes: 1), baseUrl: apiUrl),
        ),

        serializers: null,
        basePathOverride: apiUrl,
        interceptors: null,
      ),
      SocialApiHandle = SocialApi.SocialApi(
        dio: Dio(
          BaseOptions(
            connectTimeout: Duration(minutes: 1),
            baseUrl: apiUrl + '/users',
          ),
        ),

        serializers: null,
        basePathOverride: apiUrl + '/users',
        interceptors: null,
      ),
      TicketsApiHandle = TicketsApi.TicketsApi(
        dio: Dio(
          BaseOptions(connectTimeout: Duration(minutes: 1), baseUrl: apiUrl),
        ),
        serializers: null,
        basePathOverride: apiUrl,
        interceptors: null,
      ),
      RecommendationsApiHandle = RecommendationsApi.RecommendationsApi(
        dio: null,
        serializers: null,
        basePathOverride: apiUrl + '/events',
        interceptors: null,
      ),
      QnaApiHandle = QnaApi.QnaApi(
        dio: Dio(
          BaseOptions(connectTimeout: Duration(minutes: 1), baseUrl: apiUrl ),
        ),
        serializers: null,
        basePathOverride: apiUrl ,
        interceptors: null,
      )
      ;

  void setBearerAuth(String token) {
    authToken = token;
    this.AuthApiHandle = AuthApi.AuthApi(
      dio: Dio(
        BaseOptions(
          connectTimeout: Duration(minutes: 1),
          baseUrl: apiUrl + '/auth',
        ),
      ),
      serializers: null,
      basePathOverride: apiUrl + '/auth',
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['X-Session-Token'] = 'Bearer $token';
            return handler.next(options);
          },
        ),
      ],
    );
    this.ChatsApiHandle = ChatsApi.ChatsApi(
      dio: Dio(
        BaseOptions(connectTimeout: Duration(minutes: 1), baseUrl: apiUrl),
      ),
      serializers: null,
      basePathOverride: apiUrl,
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['X-Session-Token'] = 'Bearer $token';
            return handler.next(options);
          },
        ),
      ],
    );
    this.EventsApiHandle = EventsApi.EventsApi(
      dio: Dio(
        BaseOptions(
          connectTimeout: Duration(minutes: 1),
          baseUrl: apiUrl + '/events',
        ),
      ),
      serializers: null,
      basePathOverride: apiUrl + '/events',
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['X-Session-Token'] = 'Bearer $token';
            return handler.next(options);
          },
        ),
      ],
    );
    this.ContactsApiHandle = ContactsApi.ContactsApi(
      dio: null,
      serializers: null,
      basePathOverride: apiUrl,
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['X-Session-Token'] = 'Bearer $token';
            return handler.next(options);
          },
        ),
      ],
    );
    this.HistoryApiHandle = HistoryApi.HistoryApi(
      dio: null,
      serializers: null,
      basePathOverride: apiUrl + '/history',
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['X-Session-Token'] = 'Bearer $token';
            return handler.next(options);
          },
        ),
      ],
    );
    this.NotificationsApiHandle = NotificationsApi.NotificationsApi(
      dio: Dio(
        BaseOptions(connectTimeout: Duration(minutes: 1), baseUrl: apiUrl),
      ),
      serializers: null,
      basePathOverride: apiUrl,
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['X-Session-Token'] = 'Bearer $token';
            return handler.next(options);
          },
        ),
      ],
    );
    this.SocialApiHandle = SocialApi.SocialApi(
      dio: Dio(
        BaseOptions(
          connectTimeout: Duration(minutes: 1),
          baseUrl: apiUrl + '/users',
        ),
      ),
      serializers: null,
      basePathOverride: apiUrl + '/users',
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['X-Session-Token'] = 'Bearer $token';
            return handler.next(options);
          },
        ),
      ],
    );

    this.TicketsApiHandle = TicketsApi.TicketsApi(
      dio: Dio(
        BaseOptions(connectTimeout: Duration(minutes: 1), baseUrl: apiUrl),
      ),
      serializers: null,
      basePathOverride: apiUrl,
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['X-Session-Token'] = 'Bearer $token';
            return handler.next(options);
          },
        ),
      ],
    );
    this.RecommendationsApiHandle = RecommendationsApi.RecommendationsApi(
      dio: null,
      serializers: null,
      basePathOverride: apiUrl + '/events',
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['X-Session-Token'] = 'Bearer $token';
            return handler.next(options);
          },
        ),
      ],
    );
    this.QnaApiHandle = QnaApi.QnaApi(
      dio: Dio(
        BaseOptions(connectTimeout: Duration(minutes: 1), baseUrl: apiUrl ),
      ),
      serializers: null,
      basePathOverride: apiUrl ,
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['X-Session-Token'] = 'Bearer $token';
            return handler.next(options);
          },
        ),
      ],
    );
  }
}

@Openapi(
  additionalProperties: DioProperties(pubName: 'auth_api'),
  inputSpec: InputSpec(path: '../../boilertickets_apischema/schemas/auth.yaml'),
  generatorName: Generator.dio,
  runSourceGenOnOutput: true,
  outputDirectory: 'api/auth_api',
)
class AuthCodeGen {}

@Openapi(
  additionalProperties: DioProperties(pubName: 'chats_api'),
  inputSpec: InputSpec(
    path: '../../boilertickets_apischema/schemas/chats.yaml',
  ),
  generatorName: Generator.dio,
  runSourceGenOnOutput: true,
  outputDirectory: 'api/chats_api',
)
class ChatsCodeGen {}

@Openapi(
  additionalProperties: DioProperties(pubName: 'events_api'),
  inputSpec: InputSpec(
    path: '../../boilertickets_apischema/schemas/events.yaml',
  ),
  generatorName: Generator.dio,
  runSourceGenOnOutput: true,
  outputDirectory: 'api/events_api',
)
class EventsCodeGen {}

@Openapi(
  additionalProperties: DioProperties(pubName: 'notifications_api'),
  inputSpec: InputSpec(
    path: '../../boilertickets_apischema/schemas/notifications.yaml',
  ),
  generatorName: Generator.dio,
  runSourceGenOnOutput: true,
  outputDirectory: 'api/notifications_api',
)
class NotificationsCodeGen {}

@Openapi(
  additionalProperties: DioProperties(pubName: 'social_api'),
  inputSpec: InputSpec(
    path: '../../boilertickets_apischema/schemas/social.yaml',
  ),
  generatorName: Generator.dio,
  runSourceGenOnOutput: true,
  outputDirectory: 'api/social_api',
)
class SocialCodeGen {}

@Openapi(
  additionalProperties: DioProperties(pubName: 'contacts_api'),
  inputSpec: InputSpec(
    path: '../../boilertickets_apischema/schemas/contacts.yaml',
  ),
  generatorName: Generator.dio,
  runSourceGenOnOutput: true,
  outputDirectory: 'api/contacts_api',
)
class ContactsCodeGen {}

@Openapi(
  additionalProperties: DioProperties(pubName: 'history_api'),
  inputSpec: InputSpec(
    path: '../../boilertickets_apischema/schemas/history.yaml',
  ),
  generatorName: Generator.dio,
  runSourceGenOnOutput: true,
  outputDirectory: 'api/history_api',
)
class HistoryCodeGen {}

@Openapi(
  additionalProperties: DioProperties(pubName: 'recommendations_api'),
  inputSpec: InputSpec(
    path: '../../boilertickets_apischema/schemas/recommendations.yaml',
  ),
  generatorName: Generator.dio,
  runSourceGenOnOutput: true,
  outputDirectory: 'api/recommendations_api',
)
class RecommendationsCodeGen {}

@Openapi(
  additionalProperties: DioProperties(pubName: 'tickets_api'),
  inputSpec: InputSpec(
    path: '../../boilertickets_apischema/schemas/tickets.yaml',
  ),
  generatorName: Generator.dio,
  runSourceGenOnOutput: true,
  outputDirectory: 'api/tickets_api',
)
class TicketsCodeGen {}
@Openapi(
  additionalProperties: DioProperties(pubName: 'qna_api'),
  inputSpec: InputSpec(
    path: '../../boilertickets_apischema/schemas/qna.yaml'
  ), 
  generatorName: Generator.dio,
  runSourceGenOnOutput: true,
  outputDirectory: 'api/qna_api',
)

class QnaCodeGen {}