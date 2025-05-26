# Changelog

All notable changes to the DPVControl Android App will be documented in this file.

## [2.0.0] - 2025-05-26

### 🎉 Major Release - Complete Rewrite

#### Added
- **Modern UI Framework**: Complete migration to Jetpack Compose with Material Design 3
- **Enhanced API Integration**: Full support for DPV Control API v1.0.0 specification
- **Real-time Monitoring**: Live system status updates and sensor data streaming
- **Interactive Data Visualization**: Charts and graphs using MPAndroidChart
- **Comprehensive Session Management**: View, manage, and delete dive sessions
- **Advanced Remote Control**: Motor speed control with steps and lamp brightness slider
- **Settings Management**: Complete device configuration interface
- **System Information**: Detailed firmware and app version display
- **Error Handling**: Robust error management with user-friendly messages
- **Loading States**: Proper loading indicators throughout the app

#### Technical Improvements
- **Architecture**: MVVM pattern with Compose state management
- **Dependencies**: Updated to latest stable versions
  - Kotlin 1.9.20
  - Compose BOM 2023.10.01
  - AndroidX libraries 1.12.0+
  - Retrofit 2.9.0
  - OkHttp 4.12.0
- **Build System**: Gradle 8.10 with Android Gradle Plugin 8.1.4
- **Target SDK**: Updated to Android 14 (API 34)
- **Minimum SDK**: Android 5.0 (API 21)
- **Code Quality**: ProGuard rules for release optimization

#### API Endpoints
- `GET /api/data` - Sensor data retrieval
- `GET /api/sessions` - Session management
- `GET /api/settings` - Device settings
- `GET /api/version` - System information
- `POST /api/motor` - Motor control
- `POST /api/lamp` - Lamp control
- `POST /api/settings` - Settings update
- `POST /api/beeper` - Beeper control
- `POST /api/delete-all-sessions` - Session cleanup

#### UI/UX Enhancements
- **Navigation**: Bottom navigation with 6 main screens
- **Material Design 3**: Modern design language with dynamic theming
- **Responsive Layout**: Optimized for different screen sizes
- **Accessibility**: Improved accessibility features
- **Performance**: Optimized rendering and state management

#### Build & Development
- **Build Requirements**: JDK 21+ for modern Java features
- **AndroidX**: Full migration to AndroidX libraries
- **Gradle Wrapper**: Included for consistent builds
- **ProGuard**: Code obfuscation and optimization rules
- **Git Integration**: Comprehensive .gitignore for Android projects

### Changed
- **Complete UI Rewrite**: Migrated from traditional Views to Jetpack Compose
- **API Integration**: Updated from basic HTTP calls to comprehensive Retrofit implementation
- **Data Models**: Enhanced data classes for all API responses
- **Error Handling**: Improved error states and user feedback
- **Navigation**: Replaced fragment-based navigation with Compose Navigation
- **Theme System**: Updated to Material Design 3 color system

### Fixed
- **Build Issues**: Resolved Gradle wrapper and Java compatibility problems
- **Theme Compatibility**: Fixed Material3 theme attribute issues
- **AndroidX Migration**: Resolved dependency conflicts
- **Manifest Configuration**: Fixed android:exported requirements for Android 12+
- **Icon Resources**: Removed dependency on custom icons for simpler builds

### Removed
- **Legacy UI**: Removed old View-based UI components
- **Deprecated APIs**: Removed outdated API calls and models
- **Unused Dependencies**: Cleaned up unnecessary libraries
- **Build Scripts**: Removed temporary build scripts and downloads

### Build Information
- **APK Size**: ~6.67 MB
- **Build Time**: ~2-3 minutes on modern hardware
- **Java Version**: Requires JDK 21+
- **Gradle Version**: 8.10
- **Build Tools**: 33.0.1

### Development Notes
- **Code Style**: Follows Kotlin official style guide
- **Architecture**: Clean architecture with separation of concerns
- **Testing**: Unit test structure prepared (tests to be added)
- **Documentation**: Comprehensive README and inline code documentation

---

## [1.0.0] - 2024-10-29

### Initial Release
- Basic DPV control functionality
- Simple status monitoring
- Basic motor and lamp control
- Traditional Android Views UI
- Limited API integration

### Features
- System status display
- Basic sensor data viewing
- Simple remote control interface
- Manual session file management

### Technical Stack
- Traditional Android Views
- Basic HTTP networking
- Minimal error handling
- Target SDK: Android 13 (API 33) 