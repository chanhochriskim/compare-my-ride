# openapi.api.DefaultApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *https://auth.boilertickets.example.com*

Method | HTTP request | Description
------------- | ------------- | -------------
[**loginPost**](DefaultApi.md#loginpost) | **POST** /login | Authenticate and receive session token
[**logoutPost**](DefaultApi.md#logoutpost) | **POST** /logout | Invalidate a session token
[**registerPost**](DefaultApi.md#registerpost) | **POST** /register | Register a new user


# **loginPost**
> AuthResponse loginPost(authRequest)

Authenticate and receive session token

### Example
```dart
import 'package:openapi/api.dart';

final api_instance = DefaultApi();
final authRequest = AuthRequest(); // AuthRequest | 

try {
    final result = api_instance.loginPost(authRequest);
    print(result);
} catch (e) {
    print('Exception when calling DefaultApi->loginPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **authRequest** | [**AuthRequest**](AuthRequest.md)|  | 

### Return type

[**AuthResponse**](AuthResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **logoutPost**
> logoutPost()

Invalidate a session token

### Example
```dart
import 'package:openapi/api.dart';
// TODO Configure API key authorization: SessionAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('SessionAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('SessionAuth').apiKeyPrefix = 'Bearer';

final api_instance = DefaultApi();

try {
    api_instance.logoutPost();
} catch (e) {
    print('Exception when calling DefaultApi->logoutPost: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

void (empty response body)

### Authorization

[SessionAuth](../README.md#SessionAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **registerPost**
> AuthResponse registerPost(userCreate)

Register a new user

### Example
```dart
import 'package:openapi/api.dart';

final api_instance = DefaultApi();
final userCreate = UserCreate(); // UserCreate | 

try {
    final result = api_instance.registerPost(userCreate);
    print(result);
} catch (e) {
    print('Exception when calling DefaultApi->registerPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userCreate** | [**UserCreate**](UserCreate.md)|  | 

### Return type

[**AuthResponse**](AuthResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

