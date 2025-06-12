

# DPVControl Flutter App

A modern Flutter application for controlling DPV (Diver Propulsion Vehicle) systems with real-time monitoring, data visualization, and remote control capabilities.

## 🚀 Features

### Core Functionality
- **Real-time System Monitoring**: Live status updates, temperature, battery, and motor monitoring
- **Data Visualization**: Interactive charts showing historical sensor data with fl_chart
- **Session Management**: View, manage, and delete dive sessions
- **Remote Control**: Motor speed control and lamp brightness adjustment
- **Settings Management**: Configure device parameters and preferences
- **System Information**: View firmware version and device details

### Technical Features
- **Modern UI**: Built with Flutter and Material Design 3
- **HTTP API Integration**: Full support for DPV Control API v1.2.5
- **Real-time Updates**: Live data streaming and status monitoring
- **Cross-platform**: Runs on Android and iOS
- **State Management**: Provider pattern for reactive UI updates

## 📱 App Screens

The app features 6 main screens:
- **Status**: Real-time system overview with quick controls
- **Data**: Interactive sensor data charts and visualization
- **Sessions**: Dive session management and history
- **Remote**: Comprehensive motor and lamp controls
- **Settings**: Device configuration and preferences
- **Info**: System information and version details

## 🛠️ Build Requirements

### Prerequisites
- **Flutter SDK**: 3.16.0 or higher
- **Dart SDK**: 2.19.0 or higher
- **Android SDK**: API Level 21+ (Android 5.0+) for Android builds
- **Xcode**: 14.0+ for iOS builds (macOS only)

### Development Environment
- **Android Studio** or **VS Code** with Flutter extensions
- **Flutter**: 3.16.0
- **Target SDK**: Android 14 (API 34) / iOS 16.0
- **Minimum SDK**: Android 5.0 (API 21) / iOS 12.0

## 🔧 Building the Project

### Setup
```bash
# Clone the repository
git clone https://github.com/BubTec/DPVControl_App.git
cd DPVControl_App

# Get dependencies
flutter pub get

# Check Flutter setup
flutter doctor
```

### Development Build
```bash
# Run on connected device/emulator
flutter run

# Run in debug mode with hot reload
flutter run --debug

# Run on specific device
flutter devices
flutter run -d <device-id>
```

### Production Build

#### Android APK
```bash
# Build release APK
flutter build apk --release

# Build App Bundle for Play Store
flutter build appbundle --release
```

#### iOS (macOS only)
```bash
# Build iOS app
flutter build ios --release

# Build for App Store
flutter build ipa --release
```

### Build Output Locations
- **Android APK**: `build/app/outputs/apk/release/app-release.apk`
- **Android AAB**: `build/app/outputs/bundle/release/app-release.aab`
- **iOS IPA**: `build/ios/ipa/dpvcontrol_flutter.ipa`

## 📦 Dependencies

### Core Flutter Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.5
  provider: ^6.0.5              # State management
  shared_preferences: ^2.2.0    # Local storage
  fl_chart: ^0.63.0            # Data visualization
  intl: ^0.18.1                # Internationalization
  http: ^1.1.0                 # HTTP requests
  permission_handler: ^10.4.3  # Permissions
```

### Development Dependencies
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^2.0.1        # Linting rules
```

## 🌐 API Integration

The app integrates with the DPV Control API v1.2.5:

**API Specification:** [DPVControl API Specification](https://github.com/BubTec/DPVControl/blob/production_repo/api-specification.yaml)

### Default Configuration
```dart
// Default API endpoints
static const String _defaultBaseUrl = 'http://192.168.4.1';
// Alternative: 'http://4.3.2.1' (Captive Portal)
```

### Supported Endpoints
- `GET /api/status` - Real-time system status
- `GET /api/data` - Historical sensor data
- `GET /api/settings` - Device configuration
- `GET /api/version` - Firmware and version info
- `POST /api/motor` - Motor speed control
- `POST /api/lamp` - Lamp brightness control
- `POST /api/beeper` - Beeper toggle
- `POST /api/settings` - Update device settings
- `POST /api/delete-all-sessions` - Clear session data

### Data Models
The app includes comprehensive data models:
- **DPVModel**: Complete system status and sensor data
- **DPVDataPoint**: Historical sensor readings
- **DPVSettings**: Device configuration parameters
- **DPVVersion**: Firmware and version information

## 🔧 Configuration

### Network Settings
Update the API base URL in `lib/services/dpv_api_service.dart`:
```dart
static const String _defaultBaseUrl = 'http://your-device-ip';
```

### App Configuration
Update app details in `pubspec.yaml`:
```yaml
name: dpvcontrol_flutter
description: Flutter app for controlling DPV systems
version: 1.0.0+1
```

## 📋 Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   └── dpv_model.dart          # Data models
├── services/
│   └── dpv_api_service.dart    # HTTP API service
├── providers/
│   └── sessions_provider.dart   # Session management
├── screens/
│   ├── home_screen.dart        # Status overview
│   ├── data_screen.dart        # Data visualization
│   ├── sessions_screen.dart    # Session management
│   ├── remote_screen.dart      # Remote controls
│   ├── settings_screen.dart    # Device settings
│   └── info_screen.dart        # System information
├── widgets/
│   ├── device_connection_widget.dart  # Connection UI
│   ├── control_panel_widget.dart      # Quick controls
│   └── stats_widget.dart              # Status display
└── utils/
    └── theme_provider.dart     # App theming
```

## 🚀 Installation

### Android Installation

#### Option 1: Direct APK Installation
1. Download the APK from releases
2. Enable "Install unknown apps" in Android settings
3. Install the APK file
4. Grant necessary permissions

#### Option 2: Development Installation
```bash
# Install on connected Android device
flutter install

# Or build and install manually
flutter build apk --release
adb install build/app/outputs/apk/release/app-release.apk
```

### iOS Installation (Development)
```bash
# Install on connected iOS device (requires developer account)
flutter install

# Or open in Xcode for signing and installation
open ios/Runner.xcworkspace
```

## 🔍 Troubleshooting

### Common Build Issues

#### Flutter Doctor Issues
```bash
# Check Flutter installation
flutter doctor

# Fix common issues
flutter doctor --android-licenses  # Accept Android licenses
```

#### Dependency Issues
```bash
# Clean and reinstall dependencies
flutter clean
flutter pub get

# Update dependencies
flutter pub upgrade
```

#### Android Build Issues
```bash
# Clean Android build
cd android
./gradlew clean
cd ..
flutter clean
flutter build apk
```

### Runtime Issues

#### Network Connection
1. Ensure device is connected to DPV WiFi network
2. Verify DPV device IP address (default: 192.168.4.1)
3. Check firewall settings on device

#### Permission Issues
- **Android**: Internet permission is automatically granted
- **iOS**: Network permissions are handled by the system

#### App Crashes
1. Check Flutter and Dart SDK versions
2. Verify device compatibility (Android 5.0+, iOS 12.0+)
3. Check device memory and storage

### Development Issues

#### Hot Reload Not Working
```bash
# Restart with hot reload
flutter run --hot

# Full restart
flutter run --no-hot
```

#### IDE Issues
- **VS Code**: Install Flutter and Dart extensions
- **Android Studio**: Install Flutter plugin
- Restart IDE after plugin installation

## 🚀 GitHub Actions CI/CD

The project includes automated build workflows:

### Continuous Integration (`.github/workflows/ci.yml`)
- Runs on every push to main/master/develop
- Executes tests and builds debug APK
- Uploads build artifacts

### Release Build (`.github/workflows/build-release.yml`)
- Triggers on version tags (v*)
- Builds signed APK and AAB
- Creates GitHub release with assets
- Supports manual workflow dispatch

### Setting Up Secrets
For release builds, configure these GitHub secrets:
- `SIGNING_KEY`: Base64 encoded Android keystore
- `ALIAS`: Keystore alias
- `KEY_STORE_PASSWORD`: Keystore password
- `KEY_PASSWORD`: Key password

## 📝 Version History

### v2.0.0 (Current)
- **Complete Flutter Rewrite**: Migrated from native Android to Flutter
- **HTTP API Integration**: Replaced Bluetooth with WiFi/HTTP communication
- **6-Screen Architecture**: Status, Data, Sessions, Remote, Settings, Info
- **Real-time Data Visualization**: Interactive charts with fl_chart
- **Modern Material Design 3**: Updated UI with latest design principles
- **Cross-platform Support**: Ready for iOS deployment
- **GitHub Actions**: Automated CI/CD pipeline

### v1.0.0 (Legacy)
- Basic native Android implementation
- Bluetooth communication
- Limited functionality

## 🔄 Migration from v1.0

### Key Changes
1. **Communication Protocol**: Bluetooth → HTTP/WiFi
2. **Framework**: Native Android → Flutter
3. **UI Framework**: Traditional Views → Material Design 3
4. **State Management**: Manual → Provider pattern
5. **Data Visualization**: Basic → Interactive charts

### Benefits
- **Cross-platform**: Single codebase for Android and iOS
- **Better Performance**: HTTP communication is more reliable
- **Modern UI**: Material Design 3 with smooth animations
- **Maintainability**: Cleaner architecture and code organization
- **Scalability**: Easier to add new features and screens

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Run tests (`flutter test`)
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

### Development Guidelines
- Follow Flutter/Dart style guidelines
- Add tests for new features
- Update documentation
- Ensure cross-platform compatibility

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

For technical support or questions:
- **Issues**: [GitHub Issues](https://github.com/BubTec/DPVControl_App/issues)
- **Discussions**: [GitHub Discussions](https://github.com/BubTec/DPVControl_App/discussions)
- **Documentation**: Check this README and inline code comments

## 🔗 Related Projects

- **[DPVControl Firmware](https://github.com/BubTec/DPVControl)**: ESP32 firmware with API server
- **[DPV Hardware Documentation](https://bubtec.de/2024/10/29/diy-scooter-dpv-mit-aquazepp-und-dpvcontrol/)**: Hardware build guide

## 🏆 Acknowledgments

- **Flutter Team**: For the amazing cross-platform framework
- **DPV Community**: For feedback and testing
- **Contributors**: Everyone who helped improve this project

---

**Built with ❤️ for the diving community using Flutter**

