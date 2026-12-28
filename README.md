# DPVControl App

Android-App (Flutter) zur Fernsteuerung und Überwachung des DPVControl-Controllers
(Diver Propulsion Vehicle). Die App spricht die REST-API des Geräts an
(`docs/api-specification.yaml`, Stand API 1.8.0 aus dem `dev`-Branch von DPVControl).

## Funktionen

- **Status**: Akku, Spannung/Strom, Drehzahl, Temperaturen, Wassersensoren, Leck-/Feuchtewarnung, Gerätespeicher
- **Remote**: Motor starten/stoppen/Geschwindigkeit (%), schneller/langsamer, Lampenstufen, Piepser, großer Stopp-Button
- **Daten**: Live-Diagramme (Spannung, Ladezustand, Strom, eRPM, Duty, Temperaturen)
- **Sessions**: Sessions des Geräts auflisten, Diagramme ansehen, CSV teilen, alle löschen
- **Setup**: alle Geräteeinstellungen bearbeiten (Werte werden gegen die API-Grenzen geprüft), Werkseinstellungen
- **Info**: Geräteadresse, Firmware, WLAN-Status, Neustart, VESC-Bridge-Modus

## Verbindung

Mit dem WLAN des Geräts verbinden (Standard-SSID `DPVControl`). Standardadresse ist
`http://4.3.2.1`; im Heimnetz-Betrieb die IP im Tab *Info* eintragen. Die App bindet unter
Android ihren Netzwerkverkehr an das WLAN, auch wenn dieses kein Internet hat.

Die Firmware bearbeitet immer nur eine Anfrage; die App serialisiert deshalb alle Requests.

## Entwicklung

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
flutter run                   # Gerät per USB
```

Unter Windows muss der Entwicklermodus aktiv sein (Symlinks für Plugins).

## Aufbau

```
lib/api/      HTTP-Client (serialisiert, Timeouts, Fehlertexte)
lib/models/   Status, Datenpunkte, Sessions, Settings (JSON-Map, unbekannte Felder bleiben erhalten)
lib/state/    DeviceController (Verbindung, Polling, Befehle)
lib/screens/  Status, Remote, Daten, Sessions, Setup, Info
android/      Kotlin: WLAN-Binding (MethodChannel), Cleartext-HTTP erlaubt
```
