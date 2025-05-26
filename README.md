# DPVControl Android App

This is a Kotlin Android app to control DPVControl device via REST API.

Features:
- System status display
- Recent data points list
- Charts visualization
- Remote control for motor and lamp
- Settings management
- Device info

API base URL: http://4.3.2.1

Build with Android Studio or via GitHub Actions workflow.
## Downloading the APK from GitHub Actions

The APK is automatically built on every push to the `main` branch using GitHub Actions. To download the latest APK:

1. Go to the GitHub repository page: https://github.com/BubTec/DPVControl_App
2. Click on the "Actions" tab.
3. Select the latest workflow run (usually at the top of the list).
4. In the workflow run page, scroll down to the "Artifacts" section.
5. Click on the artifact named `dpvcontrol-app-debug-apk` to download the APK file.
6. Install the APK on your Android device for testing.

Make sure to enable installation from unknown sources on your device if installing outside the Play Store.


* Trigger new build to fix upload artifact issue

