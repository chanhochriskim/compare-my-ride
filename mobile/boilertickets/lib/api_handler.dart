import 'package:auth_api/auth_api.dart' as AuthApi;
import 'package:chats_api/chats_api.dart' as ChatsApi;
import 'package:events_api/events_api.dart' as EventsApi;
import 'package:notifications_api/notifications_api.dart' as NotificationsApi;
import 'package:recommendations_api/recommendations_api.dart'
    as RecommendationsApi;
import 'package:social_api/social_api.dart' as SocialApi;
import 'package:tickets_api/tickets_api.dart' as TicketsApi;
import 'package:openapi_generator_annotations/openapi_generator_annotations.dart';

String? authToken;

class ApiHandler {
  final AuthApi.AuthApi AuthApiHandle;
  final ChatsApi.ChatsApi ChatsApiHandle;
  final EventsApi.EventsApi EventsApiHandle;
  final NotificationsApi.NotificationsApi NotificationsApiHandle;
  final RecommendationsApi.RecommendationsApi RecommendationsApiHandle;
  final SocialApi.SocialApi SocialApiHandle;
  final TicketsApi.TicketsApi TicketsApiHandle;
  final String apiUrl;

  static ApiHandler? instance;

  ApiHandler(apiurl)
    : apiUrl = apiurl,
      AuthApiHandle = AuthApi.AuthApi(
        dio: null,
        serializers: null,
        basePathOverride: apiurl,
        interceptors: null,
      ),
      ChatsApiHandle = ChatsApi.ChatsApi(
        dio: null,
        serializers: null,
        basePathOverride: apiurl,
        interceptors: null,
      ),
      EventsApiHandle = EventsApi.EventsApi(
        dio: null,
        serializers: null,
        basePathOverride: apiurl,
        interceptors: null,
      ),
      NotificationsApiHandle = NotificationsApi.NotificationsApi(
        dio: null,
        serializers: null,
        basePathOverride: apiurl,
        interceptors: null,
      ),
      RecommendationsApiHandle = RecommendationsApi.RecommendationsApi(
        dio: null,
        serializers: null,
        basePathOverride: apiurl,
        interceptors: null,
      ),
      SocialApiHandle = SocialApi.SocialApi(
        dio: null,
        serializers: null,
        basePathOverride: apiurl,
        interceptors: null,
      ),
      TicketsApiHandle = TicketsApi.TicketsApi(
        dio: null,
        serializers: null,
        basePathOverride: apiurl,
        interceptors: null,
      );

  void setBearerAuth(String token) {
    authToken = token;
    AuthApiHandle.setBearerAuth("X-Session-Token", token);
    ChatsApiHandle.setBearerAuth("X-Session-Token", token);
    EventsApiHandle.setBearerAuth("X-Session-Token", token);
    NotificationsApiHandle.setBearerAuth("X-Session-Token", token);
    RecommendationsApiHandle.setBearerAuth("X-Session-Token", token);
    SocialApiHandle.setBearerAuth("X-Session-Token", token);
    TicketsApiHandle.setBearerAuth("X-Session-Token", token);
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
  additionalProperties: DioProperties(pubName: 'tickets_api'),
  inputSpec: InputSpec(
    path: '../../boilertickets_apischema/schemas/tickets.yaml',
  ),
  generatorName: Generator.dio,
  runSourceGenOnOutput: true,
  outputDirectory: 'api/tickets_api',
)
class TicketsCodeGen {}