# DPVControl Flutter App

A Flutter application for controlling DPV (Diver Propulsion Vehicle) systems, integrated with the DPVControl API v1.0.0.

## Features

- System status monitoring
- Real-time data visualization
- Session history and CSV export
- Remote control for motor and lamp
- Device settings management
- WiFi connectivity management

## API Integration

The app integrates with the DPV Control API v1.0.0:

**API Specification:** [DPVControl API Specification](https://github.com/BubTec/DPVControl/blob/production_repo/api-specification.yaml)

### Base Configuration
```dart
// Default API endpoint
static const String _defaultBaseUrl = 'http://192.168.4.1/';
```

## Getting Started

1. Install Flutter SDK (https://flutter.dev/docs/get-started/install)
2. Clone this repository
3. Run `flutter pub get` to install dependencies
4. Connect your device to the DPVControl WiFi network
5. Run `flutter run` to start the app

## Development

This app uses the following key packages:
- `provider` for state management
- `dio` for API communication
- `fl_chart` for data visualization
- `connectivity_plus` for WiFi connection management

## Building from Source

To build a release APK:
```
flutter build apk --release
```

To build for iOS:
```
flutter build ios --release
``` 