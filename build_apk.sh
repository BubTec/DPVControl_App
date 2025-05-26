#!/bin/bash

# Prüfe, ob gradlew ausführbar ist
if [ ! -x ./gradlew ]; then
  echo "Gradle Wrapper (gradlew) nicht gefunden oder nicht ausführbar. Bitte erstelle den Wrapper lokal mit 'gradle wrapper --gradle-version 7.6'."
  exit 1
fi

# Baue das Debug APK
./gradlew assembleDebug

# Prüfe, ob das APK existiert
APK_PATH="app/build/outputs/apk/debug/app-debug.apk"
if [ -f "$APK_PATH" ]; then
  echo "Build erfolgreich. APK liegt hier: $APK_PATH"
else
  echo "Build fehlgeschlagen oder APK nicht gefunden."
  exit 1
fi
