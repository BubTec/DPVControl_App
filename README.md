# DPVControl App

Android-App (Flutter) zur Fernsteuerung und Überwachung des DPVControl-Controllers
(Diver Propulsion Vehicle). Die App spricht die REST-API des Geräts an
(`docs/api-specification.yaml`, Stand API 1.12.0).

## Funktionen

- **Status**: Akku, Spannung/Strom, Drehzahl, Temperaturen, Wassersensoren, Leck-/Feuchtewarnung, Gerätespeicher
- **Remote**: Motor starten/stoppen/Geschwindigkeit (%), schneller/langsamer, Lampenstufen, Piepser, großer Stopp-Button
- **Daten**: Live-Diagramme (Spannung, Ladezustand, Strom, eRPM, Duty, Temperaturen)
- **Sessions**: Sessions des Geräts auflisten, Diagramme ansehen, CSV teilen, alle löschen
- **Setup**: alle Geräteeinstellungen bearbeiten (Werte werden gegen die API-Grenzen geprüft), Werkseinstellungen
  und prozentuale Helligkeitsregler für die LED-Leiste wie in der Weboberfläche
- **Info**: Geräteadresse, WLAN-Status, Neustart, VESC-Bridge-Modus, App- und Firmware-Updates, Problem melden (Bericht und letzte Session teilen, vorausgefülltes GitHub-Issue öffnen)

## Verbindung

Das Gerät muss für den Heimnetz-Betrieb im Tab *Setup* mit dem Heim-WLAN
verbunden werden. Seine IP lässt sich im Tab *Info* eintragen; zeigt das Gerät
sie bei einer Verbindung über sein eigenes WLAN an, merkt die App sie sich
automatisch. Bei einer neuen Verbindung versucht die App zuerst die gespeicherte
Heimnetzadresse und fällt sonst auf das Geräte-WLAN zurück (Standard-SSID
`DPVControl`, Adresse `http://4.3.2.1`). Ein WLAN-Wechsel kann unter Android
eine Bestätigung erfordern. Automatische Verbindungsversuche öffnen den Android-
Dialog nur, wenn das gespeicherte WLAN bei der Suche gefunden wurde. Ist die
Suche nicht möglich, kann die Verbindung über **Erneut** manuell gestartet
werden. Ändert sich die Heimnetz-IP, muss sie gegebenenfalls
erneut eingetragen oder über das Geräte-WLAN übernommen werden; ein Netzwerkscan
findet nicht statt. Eine feste DHCP-Zuordnung im Router vermeidet IP-Wechsel.

Die Firmware bearbeitet immer nur eine Anfrage; die App serialisiert deshalb alle Requests.

## Controller-Firmware aktualisieren

Unter **Info → Controller-Firmware** prüft die App ab Firmware 3.0.8 auf
neuere stabile DPVControl-Releases. Nach Bestätigung lädt der Controller
`firmware.bin` selbst über sein Heim-WLAN mit Internetzugang, installiert die
Firmware und startet neu. Die Handy-App wird dabei nicht aktualisiert.
Über **Andere Firmware-Versionen laden** können auch frühere Releases oder
Vorabversionen ausgewählt werden. Ältere Firmware ist möglicherweise nicht mit
den aktuellen Einstellungen kompatibel.

Für ältere Firmware oder Entwicklungsstände ohne automatische Update-Funktion
öffnet **Manuelle Update-Seite öffnen** das Upload-Formular des Controllers
im Browser. Das Handy muss dafür mit dem Heimnetz oder dem Geräte-WLAN
verbunden sein.

## Android-App-Updates veröffentlichen

GitHub Actions baut und testet die App, wenn ein Push auf `main` den App-Code,
Android-Dateien, Assets oder Abhängigkeiten ändert. Der Workflow stellt
`app-release.apk` im jeweiligen Lauf unter **Artifacts** bereit. Unter
**Actions → Build and publish APK → Run workflow** lässt sich auch manuell
eine Test-APK bauen.

Die App prüft beim Start und beim Zurückkehren in die App, ob ein neueres
stabiles GitHub-Release mit `app-release.apk` verfügbar ist. Unter
**Info → App-Updates** lässt sich die Suche auch manuell starten. Über
**Aktualisieren** lädt die App die APK herunter und öffnet den Android-Installer.
Falls Android zuerst die Installation aus dieser Quelle freigeben lässt, nach
der Freigabe zur App zurückkehren und erneut auf **Aktualisieren** tippen.

1. In GitHub Actions die Secrets `APK_KEYSTORE_BASE64` (Keystore als Base64),
   `APK_KEYSTORE_PASSWORD`, `APK_KEY_ALIAS` und `APK_KEY_PASSWORD` hinterlegen.
   Für alle Releases denselben Signaturschlüssel verwenden. Bisherige Builds
   mit einem anderen Schlüssel lassen sich nicht direkt durch das erste
   Release ersetzen; bei einer nötigen Neuinstallation gehen lokale App-Daten
   verloren.
2. Der Workflow veröffentlicht standardmäßig im Quell-Repository. Ist dieses
   privat, die Actions-Variable `APK_RELEASE_REPOSITORY` auf ein öffentliches
   Release-Repository (`Owner/Repo`) setzen. Zusätzlich `APK_RELEASE_TOKEN` als
   Actions-Secret mit Schreibzugriff auf **Contents** dieses Release-Repositorys
   hinterlegen. Dort werden nur das Release und die APK veröffentlicht.
3. Ein Push mit App-Änderungen nach `main` startet den Workflow. Er erhöht
   automatisch Patch-Version und Android-Buildnummer anhand der GitHub-Actions-
   Laufnummer gegenüber der Basisversion in `pubspec.yaml`. Die erzeugte Version
   gilt für die APK und das Release; die Datei im Repository bleibt unverändert.
   Ein erneut gestarteter Lauf behält dieselbe Laufnummer und Version.
   Mit eingerichteter Signatur erstellt der Workflow das Release mit
   `app-release.apk`. Bestehende Releases werden nicht überschrieben.
   Alternativ einen Versions-Tag `vMAJOR.MINOR.PATCH` pushen oder den
   Workflow auf `main` mit **Publish a signed release from main** starten.
   Ohne Signatur-Secrets liefern Pushes auf `main` und Versionstags nur eine
   Test-APK unter **Artifacts**.

## Entwicklung

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
flutter run                   # Gerät per USB
```

Für die Entwicklung wird Flutter 3.50.4 oder neuer empfohlen. Unter Windows
muss der Entwicklermodus aktiv sein (Symlinks für Plugins).

Die schreibgeschützten Integrationstests laufen auf einem angeschlossenen
Android-Gerät oder Emulator gegen einen ausdrücklich angegebenen Controller
oder Scooter-Emulator:

```sh
flutter test integration_test/device_read_only_test.dart \
  --dart-define=DPV_TEST_URL='http://<host>:<port>'
```

Die Tests lesen Status, Version, Einstellungen, Daten und Sessions; sie senden
keine Steuerbefehle und ändern keine Geräteeinstellungen. Ohne `DPV_TEST_URL`
werden sie übersprungen. Flutter installiert dafür einen Test-Build der App und
deinstalliert ihn standardmäßig nach dem Test; verwende deshalb ein Testgerät
oder einen Emulator und sichere gegebenenfalls zuvor lokale App-Daten.

## Aufbau

```
lib/api/      HTTP-Client (serialisiert, Timeouts, Fehlertexte)
lib/models/   Status, Datenpunkte, Sessions, Settings (JSON-Map, unbekannte Felder bleiben erhalten)
lib/state/    DeviceController (Verbindung, Polling, Befehle)
lib/screens/  Status, Remote, Daten, Sessions, Setup, Info
android/      Kotlin: WLAN-Binding (MethodChannel), Cleartext-HTTP erlaubt
```
