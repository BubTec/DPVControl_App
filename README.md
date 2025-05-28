# DPVControl Android App

A modern Android application for controlling DPV (Diver Propulsion Vehicle) systems with real-time monitoring, data visualization, and remote control capabilities.

## 🚀 Features

### Core Functionality
- **Real-time System Monitoring**: Live status updates, temperature, pressure, and battery monitoring
- **Data Visualization**: Interactive charts showing historical sensor data
- **Session Management**: View, manage, and delete dive sessions
- **Remote Control**: Motor speed control and lamp brightness adjustment
- **Settings Management**: Configure device parameters and preferences
- **System Information**: View firmware version and device details

### Technical Features
- **Modern UI**: Built with Jetpack Compose and Material Design
- **REST API Integration**: Full support for DPV Control API v1.0.0
- **Real-time Updates**: Live data streaming and status monitoring
- **Offline Capability**: Local data caching and session storage
- **Error Handling**: Comprehensive error management and user feedback

## 📱 Screenshots

The app features 6 main screens:
- **Status**: Real-time system overview
- **Data**: Interactive sensor data charts
- **Sessions**: Dive session management
- **Remote**: Motor and lamp controls
- **Settings**: Device configuration
- **Info**: System information and version details

## 🛠️ Build Requirements

### Prerequisites
- **Java Development Kit**: JDK 21 or higher
- **Android SDK**: API Level 21+ (Android 5.0+)
- **Android Build Tools**: 33.0.1 or higher
- **Gradle**: 8.4+ (included via wrapper)

### Development Environment
- **Android Studio**: Arctic Fox or newer (recommended)
- **Kotlin**: 1.9.20
- **Compose**: 1.5.4
- **Target SDK**: Android 14 (API 34)
- **Minimum SDK**: Android 5.0 (API 21)

## 🔧 Building the Project

### Quick Start (Complete Build + Sign)
```bash
# 1. Build unsigned APK
.\gradlew.bat assembleRelease

# 2. Set environment (Windows)
$env:ANDROID_HOME="${env:LOCALAPPDATA}\Android\Sdk"

# 3. Create keystore (one-time)
keytool -genkey -v -keystore debug.keystore -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US"

# 4. Sign APK
& "${env:ANDROID_HOME}\build-tools\33.0.1\apksigner.bat" sign --ks debug.keystore --ks-key-alias androiddebugkey --ks-pass pass:android --key-pass pass:android --out app-release-final.apk app\build\outputs\apk\release\app-release-unsigned.apk

# 5. Install on device
adb install app-release-final.apk
```

### Option 1: Android Studio (Recommended)
1. Open Android Studio
2. Select "Open an existing project"
3. Navigate to the project directory
4. Wait for Gradle sync to complete
5. Click "Build" → "Build Bundle(s) / APK(s)" → "Build APK(s)"
6. Sign the APK using the commands above

### Option 2: Command Line
```bash
# Windows
.\gradlew.bat assembleRelease

# macOS/Linux
./gradlew assembleRelease
```

### Build Output
The unsigned APK will be generated at:
```
app/build/outputs/apk/release/app-release-unsigned.apk
```

**Note**: The unsigned APK cannot be installed directly. You need to sign it first (see Installation section below).

## 📦 Dependencies

### Core Android Libraries
- **AndroidX Core**: 1.12.0
- **AndroidX AppCompat**: 1.6.1
- **Lifecycle Runtime**: 2.7.0
- **Activity Compose**: 1.8.2

### Jetpack Compose
- **Compose BOM**: 2023.10.01
- **Material3**: Latest
- **Navigation Compose**: 2.7.5
- **ViewModel Compose**: 2.7.0

### Networking
- **Retrofit**: 2.9.0
- **Gson Converter**: 2.9.0
- **OkHttp Logging**: 4.12.0

### Data Visualization
- **MPAndroidChart**: v3.1.0

### Coroutines
- **Kotlinx Coroutines**: 1.7.3

## 🌐 API Integration

The app integrates with the DPV Control API v1.0.0:

**API Specification:** [DPVControl API Specification](https://github.com/BubTec/DPVControl/blob/production_repo/api-specification.yaml)

### Base Configuration
```kotlin
// Default API endpoint
private const val BASE_URL = "http://192.168.4.1/"
```

### Supported Endpoints
- `GET /api/data` - Sensor data retrieval
- `GET /api/sessions` - Session management
- `GET /api/settings` - Device settings
- `GET /api/version` - System information
- `POST /api/motor` - Motor control
- `POST /api/lamp` - Lamp control
- `POST /api/settings` - Settings update
- `POST /api/beeper` - Beeper control
- `POST /api/delete-all-sessions` - Session cleanup

### API Models
The app includes comprehensive data models for:
- System status and sensor data
- Device settings and configuration
- Session information and management
- Error handling and responses

## 🔧 Configuration

### Network Settings
Update the API base URL in `DPVControlApi.kt`:
```kotlin
private const val BASE_URL = "http://your-device-ip/"
```

### Build Variants
- **Debug**: Development build with logging
- **Release**: Production build with optimizations

## 📋 Project Structure

```
app/
├── src/main/
│   ├── java/com/bubtec/dpvcontrolapp/
│   │   ├── api/           # API integration and models
│   │   ├── ui/            # Compose UI components
│   │   └── MainActivity.kt
│   ├── res/
│   │   ├── values/        # Themes and strings
│   │   └── mipmap-*/      # App icons
│   └── AndroidManifest.xml
├── build.gradle           # App-level build configuration
└── proguard-rules.pro     # Code obfuscation rules
```

## 🚀 Installation

### APK Signing (Required)
The build process generates an unsigned APK that must be signed before installation:

#### Option 1: Automatic Signing (Recommended)
```bash
# Set environment variables
$env:ANDROID_HOME="${env:LOCALAPPDATA}\Android\Sdk"

# Create debug keystore (one-time setup)
keytool -genkey -v -keystore debug.keystore -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US"

# Sign the APK
& "${env:ANDROID_HOME}\build-tools\33.0.1\apksigner.bat" sign --ks debug.keystore --ks-key-alias androiddebugkey --ks-pass pass:android --key-pass pass:android --out app-release-final.apk app\build\outputs\apk\release\app-release-unsigned.apk

# Verify signature
& "${env:ANDROID_HOME}\build-tools\33.0.1\apksigner.bat" verify --verbose app-release-final.apk
```

#### Option 2: Manual Signing
```bash
# Create your own keystore
keytool -genkey -v -keystore my-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias my-key-alias

# Sign with jarsigner (legacy method)
jarsigner -verbose -sigalg SHA1withRSA -digestalg SHA1 -keystore my-release-key.jks app-release-unsigned.apk my-key-alias

# Optimize with zipalign
& "${env:ANDROID_HOME}\build-tools\33.0.1\zipalign.exe" -v 4 app-release-unsigned.apk app-release-signed.apk
```

### Device Installation

#### Option 1: ADB Installation (Recommended)
```bash
# Install via ADB
adb install app-release-final.apk

# Or force reinstall if already installed
adb install -r app-release-final.apk
```

#### Option 2: Direct Installation
1. Copy `app-release-final.apk` to your Android device
2. Enable "Developer Options" on your Android device
3. Enable "Install unknown apps" for your file manager
4. Tap the APK file and follow installation prompts

### Current Build Information
- **Latest APK**: `app-release-final.apk`
- **Size**: ~7.0 MB (7,043,046 bytes)
- **Signature**: Multi-schema (v1, v2, v3) for maximum compatibility
- **Min Android Version**: 5.0 (API 21)
- **Target Android Version**: 14 (API 34)

## 🔍 Troubleshooting

### Common Build Issues
1. **Java Version**: Ensure JDK 21+ is installed and set as JAVA_HOME
2. **Android SDK**: Verify Android SDK path in local.properties
3. **Gradle Sync**: Clean and rebuild if sync fails
4. **Dependencies**: Check internet connection for dependency downloads
5. **Gradle Wrapper Issues**: Use direct Gradle installation if wrapper fails

### APK Signing Issues
1. **"Invalid APK" Error**: APK must be signed before installation
2. **Keystore Not Found**: Create debug keystore as shown in installation section
3. **Permission Denied**: Ensure Android SDK build-tools are properly installed
4. **Signature Verification Failed**: Use modern apksigner instead of jarsigner

### Installation Issues
1. **"App not installed"**: Check Android version compatibility (min API 21)
2. **"Unknown sources blocked"**: Enable "Install unknown apps" in settings
3. **"Parsing error"**: APK may be corrupted during transfer, re-download
4. **Architecture mismatch**: Very rare, try rebuilding APK

### Runtime Issues
1. **Network Connection**: Verify device is connected to DPV WiFi network
2. **API Endpoint**: Confirm correct IP address in API configuration
3. **Permissions**: Ensure INTERNET permission is granted
4. **App Crashes**: Check Android version compatibility and available memory

### Build Environment Setup
```bash
# Verify Java installation
java -version

# Verify Android SDK
echo $env:ANDROID_HOME

# Verify Gradle
gradle --version

# Clean build if issues persist
.\gradlew.bat clean
.\gradlew.bat assembleRelease
```

## 📝 Version History

### v2.0 (Current)
- Complete rewrite with Jetpack Compose
- Full API v1.0.0 integration
- Modern Material Design 3 UI
- Enhanced data visualization
- Improved session management
- Real-time monitoring capabilities

### v1.0 (Legacy)
- Basic DPV control functionality
- Simple UI with traditional Views
- Limited API integration

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For technical support or questions:
- Create an issue in the GitHub repository
- Check the troubleshooting section above
- Review the API documentation

## 🔗 Related Projects

- [DPV Control API](https://github.com/your-repo/dpv-control-api) - Backend API specification
- [DPV Hardware](https://github.com/your-repo/dpv-hardware) - Hardware documentation

---

**Built with ❤️ for the diving community**

