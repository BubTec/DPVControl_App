


# Changelog - DPVControl Flutter App

All notable changes to the DPVControl Flutter App will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2024-12-12

### 🎉 Major Release - Flutter Migration

#### Added
- **Flutter Framework**: Complete migration from native Android to Flutter for cross-platform support
- **HTTP API Integration**: Full support for DPV Control API v1.2.5 specification
- **6-Screen Architecture**: 
  - Status screen with real-time monitoring and quick controls
  - Data screen with interactive sensor data visualization using fl_chart
  - Sessions screen for dive session management
  - Remote screen for comprehensive motor and lamp controls
  - Settings screen for device configuration
  - Info screen for system information and diagnostics
- **Real-time Data Visualization**: Interactive charts and graphs with fl_chart library
- **WiFi Connection Management**: Device discovery and connection via HTTP
- **Material Design 3**: Modern UI with Flutter's latest design system
- **Provider State Management**: Reactive state management throughout the app
- **Comprehensive Data Models**: 
  - `DPVModel` with complete system status (battery, motor, sensors, etc.)
  - `DPVDataPoint` for historical sensor data
  - `DPVSettings` for device configuration
  - `DPVVersion` for firmware information
- **GitHub Actions CI/CD**: Automated build and release pipeline
- **Cross-platform Support**: Ready for both Android and iOS deployment

#### Technical Implementation
- **Framework**: Flutter 3.16.0+ with Dart 2.19.0+
- **State Management**: Provider pattern for reactive UI updates
- **HTTP Client**: Native Dart HTTP package for API communication
- **Data Visualization**: fl_chart for interactive sensor data charts
- **Local Storage**: shared_preferences for app settings
- **Permissions**: permission_handler for device permissions
- **Internationalization**: intl package for date/time formatting

#### API Endpoints Integration
- `GET /api/status` - Real-time system status and sensor data
- `GET /api/data` - Historical sensor data with filtering
- `GET /api/settings` - Device configuration parameters
- `GET /api/version` - Firmware and version information
- `POST /api/motor` - Motor speed control (0-100%)
- `POST /api/lamp` - Lamp brightness control (0-5 levels)
- `POST /api/beeper` - Beeper enable/disable
- `POST /api/settings` - Update device configuration
- `POST /api/delete-all-sessions` - Clear session data

#### UI/UX Features
- **Bottom Navigation**: 6 main screens with intuitive navigation
- **Real-time Updates**: Live status polling every 2 seconds
- **Interactive Charts**: Touch-enabled data visualization
- **Connection Management**: WiFi device discovery with preset URLs
- **Quick Controls**: Motor and lamp controls on status screen
- **Emergency Stop**: Prominent emergency stop functionality
- **Status Indicators**: Visual indicators for all system states
- **Error Handling**: User-friendly error messages and recovery

#### Device Communication
- **Protocol**: HTTP/WiFi (replaced Bluetooth)
- **Default URLs**: 
  - `http://192.168.4.1` (AP Mode)
  - `http://4.3.2.1` (Captive Portal)
- **Connection Timeout**: 5-second timeout for reliability
- **Auto-reconnect**: Automatic reconnection on connection loss
- **Status Polling**: 2-second intervals for real-time updates

#### Build & Deployment
- **Android**: APK and AAB builds with proper signing
- **iOS**: Ready for iOS deployment (requires Xcode)
- **GitHub Actions**: Automated CI/CD pipeline
- **Release Management**: Automated releases with APK/AAB artifacts
- **Code Quality**: Dart analyzer and formatting checks

### Changed
- **Communication Protocol**: Migrated from Bluetooth to HTTP/WiFi
- **Framework**: Complete migration from native Android to Flutter
- **UI Framework**: Replaced Android Views with Flutter widgets
- **Data Models**: Expanded to match DPV Control API v1.2.5
- **Navigation**: Implemented Flutter bottom navigation
- **State Management**: Moved to Provider pattern
- **App Architecture**: Clean separation of services, models, and UI

### Removed
- **Bluetooth Dependencies**: Removed flutter_bluetooth_serial
- **Native Android Code**: Replaced with Flutter implementation
- **Legacy UI Components**: All Android Views replaced with Flutter widgets
- **Bluetooth Service**: Replaced with HTTP API service

### Fixed
- **Network Connectivity**: Reliable HTTP-based communication
- **Real-time Updates**: Consistent status polling and data refresh
- **UI Responsiveness**: Smooth animations and state updates
- **Error Handling**: Better error messages and recovery mechanisms
- **Cross-platform Compatibility**: Consistent behavior across platforms

### Security
- **Network Permissions**: Proper Android manifest configuration
- **API Communication**: Secure HTTP communication with timeout handling
- **Error Handling**: Safe error handling without exposing sensitive data

### Performance
- **Memory Usage**: Efficient state management with Provider
- **Network Efficiency**: Optimized API calls with proper caching
- **UI Performance**: Smooth 60fps animations with Flutter
- **Battery Usage**: Efficient polling and background handling

### Development Experience
- **Hot Reload**: Fast development with Flutter's hot reload
- **Code Organization**: Clean architecture with proper separation
- **Documentation**: Comprehensive README and inline documentation
- **Testing**: Test structure prepared for unit and widget tests
- **CI/CD**: Automated builds and releases

---

## Migration Guide from v1.0 (Native Android)

### Breaking Changes
1. **Communication Method**: Bluetooth → HTTP/WiFi
2. **Platform**: Native Android → Flutter (cross-platform)
3. **Connection Setup**: Bluetooth pairing → WiFi network connection
4. **App Installation**: New package name and signing

### Prerequisites for Migration
- DPV device with HTTP API support (firmware v1.2.5+)
- WiFi connectivity on DPV device
- Android 5.0+ or iOS 12.0+ mobile device

### Migration Benefits
- **Better Reliability**: HTTP communication is more stable than Bluetooth
- **Cross-platform**: Single codebase for Android and iOS
- **Modern UI**: Material Design 3 with smooth animations
- **Better Performance**: More efficient data handling and visualization
- **Real-time Data**: Interactive charts and live monitoring
- **Easier Maintenance**: Cleaner architecture and code organization

### Migration Steps
1. **Update DPV Firmware**: Ensure device runs firmware with HTTP API support
2. **Configure WiFi**: Set up DPV device for WiFi connectivity
3. **Install Flutter App**: Download and install new Flutter-based app
4. **Connect to Network**: Connect mobile device to DPV's WiFi network
5. **Use New Interface**: Connect via HTTP using the new connection interface

### New Features Available After Migration
- Interactive data visualization with charts
- Real-time sensor monitoring
- Comprehensive remote control interface
- Device settings management
- System information and diagnostics
- Session management and history

---

## [1.0.0] - 2024-10-29 (Legacy Native Android)

### Initial Release
- Native Android implementation
- Bluetooth communication with DPV device
- Basic status monitoring and control
- Simple UI with traditional Android Views
- Limited API integration

### Features
- System status display
- Basic sensor data viewing
- Simple remote control interface
- Manual session file management
- Bluetooth device pairing and connection

### Technical Stack
- Native Android with Java/Kotlin
- Traditional Android Views and Fragments
- Bluetooth Serial communication
- Basic HTTP networking
- Target SDK: Android 13 (API 33)
- Minimum SDK: Android 5.0 (API 21)

### Limitations
- Android-only platform
- Bluetooth connectivity issues
- Limited data visualization
- Basic error handling
- Manual session management


