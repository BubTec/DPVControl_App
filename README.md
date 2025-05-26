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


## Lokaler Build mit Gradle Wrapper

Falls der automatische Build via GitHub Actions nicht funktioniert, kannst du das APK lokal bauen:

1. Installiere Gradle auf deinem Rechner: https://gradle.org/install/
2. Wechsle in das Projektverzeichnis (dort, wo die build.gradle Datei liegt).
3. Erzeuge den Gradle Wrapper mit:
   ```
   gradle wrapper --gradle-version 7.6
   ```
4. Baue das Projekt mit dem Wrapper:
   ```
   ./gradlew assembleDebug
   ```
   (Unter Windows: `gradlew.bat assembleDebug`)
5. Das APK findest du unter `app/build/outputs/apk/debug/app-debug.apk`.

Alternativ kann ich die Wrapper-Dateien manuell bereitstellen, falls gewünscht.


## APK Download aus GitHub Actions

Nach einem erfolgreichen Build findest du das APK als Artefakt in der GitHub Actions Build-Übersicht:

1. Gehe im GitHub Repository auf den Reiter "Actions".
2. Wähle den letzten erfolgreichen Build-Workflow aus (z.B. "Android CI").
3. Klicke auf den Job "build".
4. Scrolle nach unten zum Abschnitt "Artifacts".
5. Klicke auf den Link "dpvcontrol-app-debug-apk" zum Herunterladen des APK.

Das heruntergeladene APK kannst du dann auf deinem Android-Gerät installieren und testen.

