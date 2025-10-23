
## Requirements

Dart 2.12 or later

## Installation & Usage

1. In `pubspec.yaml`, disable the local dependencies (api deps, see below) by commenting them out.
2. Run `flutter pub get` and then `dart run build_runner build` to build the api deps.
3. Once you've built the deps, uncomment the local `pubspec.yaml` dependencies and use the api as seen in the login/register/ticket pages


### Local
To use the package in your local drive, add the following dependency to your pubspec.yaml
```
dependencies:
  openapi:
    path: /path/to/openapi
```

## Tests

TODO

## Getting Started

Please follow the [installation procedure](#installation--usage) and then run the following:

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

## Documentation for API Endpoints

Once apis have been built, see individual folders for documentation. They can also be accessed from the backend by going to `http:<backendurl:port>/swagger-ui/index.html`
