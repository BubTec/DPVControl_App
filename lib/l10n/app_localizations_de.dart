// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get language => 'Sprache';

  @override
  String get titleRemote => 'Fernbedienung';

  @override
  String get titleData => 'Daten';

  @override
  String get titleSettings => 'Einstellungen';

  @override
  String get navStatus => 'Status';

  @override
  String get navRemote => 'Remote';

  @override
  String get navSessions => 'Sessions';

  @override
  String get navSetup => 'Setup';

  @override
  String get navInfo => 'Info';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get start => 'Starten';

  @override
  String get delete => 'Löschen';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get update => 'Aktualisieren';

  @override
  String get reload => 'Neu laden';

  @override
  String get retry => 'Erneut';

  @override
  String get later => 'Später';

  @override
  String get saveAndConnect => 'Speichern und verbinden';

  @override
  String connectingWifi(Object ssid) {
    return 'Verbinde mit WLAN $ssid – ggf. im Systemdialog bestätigen …';
  }

  @override
  String connectingTo(Object url) {
    return 'Verbinde mit $url …';
  }

  @override
  String notConnectedTo(Object url) {
    return 'Nicht verbunden mit $url. Mit dem DPV-WLAN verbinden (Standard: DPVControl).';
  }

  @override
  String get noNewerAppVersion => 'Keine neuere App-Version mit APK verfügbar.';

  @override
  String get updateCheckFailed => 'Update-Prüfung fehlgeschlagen.';

  @override
  String get invalidReleaseData =>
      'GitHub hat ungültige Release-Daten geliefert.';

  @override
  String get allowInstall =>
      'Erlaube die Installation für DPVControl. Kehre danach zur App zurück und tippe erneut auf „Aktualisieren“.';

  @override
  String get updateDownloadFailed => 'Update konnte nicht geladen werden.';

  @override
  String get appUpdates => 'App-Updates';

  @override
  String get appVersion => 'App-Version';

  @override
  String get checkingUpdates => 'Suche nach Updates …';

  @override
  String get checkUpdates => 'Nach Updates suchen';

  @override
  String updateLoading(Object version) {
    return 'DPVControl $version wird geladen …';
  }

  @override
  String updateAvailable(Object version) {
    return 'DPVControl $version ist verfügbar.';
  }

  @override
  String get leakTitle => 'Wassereinbruch!';

  @override
  String get leakFront => 'Sensor vorne meldet Wasser';

  @override
  String get leakBack => 'Sensor hinten meldet Wasser';

  @override
  String get alarmStoredFront => 'Gespeicherter Alarm: vorne';

  @override
  String get alarmStoredBack => 'Gespeicherter Alarm: hinten';

  @override
  String get alarmStored => 'Gespeicherter Alarm';

  @override
  String get resetAlarmTitle => 'Alarm zurücksetzen?';

  @override
  String get resetAlarmMessage =>
      'Nur zurücksetzen, wenn das Gehäuse geprüft und trocken ist.';

  @override
  String get leakAlarmResetDone => 'Leckalarm zurückgesetzt';

  @override
  String get resetLeakAlarm => 'Leckalarm zurücksetzen';

  @override
  String get highHumidity => 'Hohe Luftfeuchtigkeit';

  @override
  String get highHumidityText =>
      'Feuchtigkeit im Gehäuse über dem Warnwert. Gehäuse prüfen.';

  @override
  String get loggingPaused => 'Aufzeichnung pausiert';

  @override
  String get loggingPausedText =>
      'Gerätespeicher voll oder nicht verfügbar. Alte Sessions löschen.';

  @override
  String get battery => 'Akku';

  @override
  String get voltage => 'Spannung';

  @override
  String get inputCurrent => 'Eingangsstrom';

  @override
  String get drive => 'Antrieb';

  @override
  String get running => 'läuft';

  @override
  String get off => 'aus';

  @override
  String get on => 'an';

  @override
  String get speed => 'Drehzahl';

  @override
  String get dutyCycle => 'Duty-Cycle';

  @override
  String get motorCurrent => 'Motorstrom';

  @override
  String get motorTemperature => 'Motortemperatur';

  @override
  String get mosfetTemperature => 'MOSFET-Temperatur';

  @override
  String get device => 'Gerät';

  @override
  String get lamp => 'Lampe';

  @override
  String lampLevelOf(Object level, Object max) {
    return 'Stufe $level / $max';
  }

  @override
  String get beeper => 'Piepser';

  @override
  String get waterSensors => 'Wassersensor vorne / hinten';

  @override
  String get wet => 'NASS';

  @override
  String get dry => 'trocken';

  @override
  String get environment => 'Umgebung';

  @override
  String get totalUptime => 'Betriebszeit gesamt';

  @override
  String get deviceStorage => 'Gerätespeicher';

  @override
  String storageUsed(Object used, Object total) {
    return '$used von $total belegt';
  }

  @override
  String get motorStop => 'MOTOR STOPP';

  @override
  String get motor => 'Motor';

  @override
  String get slower => 'Langsamer';

  @override
  String get faster => 'Schneller';

  @override
  String setSpeed(Object percent) {
    return 'Geschwindigkeit setzen ($percent %)';
  }

  @override
  String startMotorPercent(Object percent) {
    return 'Motor starten ($percent %)';
  }

  @override
  String get startMotorTitle => 'Motor starten?';

  @override
  String startMotorMessage(Object percent) {
    return 'Der Antrieb startet mit $percent %. Sicherstellen, dass der Propeller frei ist.';
  }

  @override
  String get lampOff => 'Aus';

  @override
  String lampLevel(Object level) {
    return 'Stufe $level';
  }

  @override
  String get beeping => 'piept gerade';

  @override
  String get beeperSubtitle => 'Signaltöne des Geräts';

  @override
  String livePoints(Object count) {
    return '$count Messpunkte (live, ca. 1 pro Sekunde)';
  }

  @override
  String get noConnectionLast => 'Keine Verbindung – letzte Messwerte';

  @override
  String get notEnoughData => 'Noch nicht genug Daten für Diagramme.';

  @override
  String get stateOfCharge => 'Ladezustand';

  @override
  String get current => 'Strom';

  @override
  String get input => 'Eingang';

  @override
  String get temperatures => 'Temperaturen';

  @override
  String get noData => 'Keine Daten';

  @override
  String get deleteAllTitle => 'Alle Sessions löschen?';

  @override
  String get deleteAllMessage =>
      'Alle aufgezeichneten Sessions auf dem Gerät werden unwiderruflich gelöscht.';

  @override
  String sessionsDeleted(Object count) {
    return '$count Sessions gelöscht';
  }

  @override
  String get connectToLoadSessions => 'Verbinden, um Sessions zu laden.';

  @override
  String get noSessions => 'Keine Sessions auf dem Gerät.';

  @override
  String get deleteAll => 'Alle löschen';

  @override
  String parts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teile',
      one: '1 Teil',
    );
    return '$_temp0';
  }

  @override
  String dataPointsParts(Object count, Object parts) {
    return '$count Messpunkte · $parts';
  }

  @override
  String get truncated => 'gekürzt';

  @override
  String exportFailed(Object error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get shareCsv => 'CSV teilen';

  @override
  String get summary => 'Zusammenfassung';

  @override
  String get duration => 'Dauer';

  @override
  String get pointsTotalChart => 'Messpunkte (gesamt / im Diagramm)';

  @override
  String get batteryStartEnd => 'Akku Start → Ende';

  @override
  String get maxInputCurrent => 'Max. Eingangsstrom (im Diagramm)';

  @override
  String get maxMotorTemperature => 'Max. Motortemperatur (im Diagramm)';

  @override
  String get rebootTitle => 'Gerät neu starten?';

  @override
  String get rebootMessage =>
      'Der ESP32 startet neu und ist ca. 30 Sekunden nicht erreichbar. Der Motor wird gestoppt.';

  @override
  String get restart => 'Neustart';

  @override
  String get rebootDone => 'Neustart ausgelöst';

  @override
  String get bridgeTitle => 'VESC-Bridge starten?';

  @override
  String get bridgeMessage =>
      'Das Gerät startet im Bridge-Modus neu (nur WLAN + VESC-Durchleitung, TCP-Port 65102). Motorsteuerung, Tasten und Aufzeichnung sind dann inaktiv. Aus- und wieder Einschalten kehrt zur normalen Firmware zurück.';

  @override
  String bridgeStarting(Object address) {
    return 'VESC-Bridge startet: $address';
  }

  @override
  String get motorRunningStopFirst => 'Motor läuft – zuerst stoppen.';

  @override
  String get connection => 'Verbindung';

  @override
  String get homeAddressLabel => 'Heimnetz-IP oder Geräteadresse';

  @override
  String get homeAddressHelper =>
      'Leer lassen, wenn nur das Geräte-WLAN genutzt wird.';

  @override
  String savedHome(Object url) {
    return 'Gespeichertes Heimnetz: $url';
  }

  @override
  String get notConfigured => 'nicht eingerichtet';

  @override
  String get homePreferred =>
      'Heimnetz wird bevorzugt; sonst wird das Geräte-WLAN verwendet. Die Heimnetz-IP wird auch aus dem Gerätestatus übernommen.';

  @override
  String get deviceWifi => 'Gerät-WLAN';

  @override
  String get savedWifi => 'Gespeichertes WLAN';

  @override
  String get autoJoin => 'WLAN automatisch verbinden';

  @override
  String get autoJoinText =>
      'Die App verbindet sich selbst mit dem gespeicherten WLAN.';

  @override
  String get changeWifi => 'WLAN / Passwort ändern';

  @override
  String get setupWifi => 'WLAN einrichten';

  @override
  String get connectedWith => 'Verbunden mit';

  @override
  String get uptime => 'Laufzeit seit Start';

  @override
  String get wifiMode => 'WLAN-Modus';

  @override
  String get accessPoint => 'Access Point';

  @override
  String get homeNetwork => 'Heimnetz';

  @override
  String get maintenance => 'Wartung';

  @override
  String get startBridge => 'VESC-Bridge starten';

  @override
  String get rebootDevice => 'Gerät neu starten';

  @override
  String get reportProblem => 'Problem melden';

  @override
  String shareFailed(Object error) {
    return 'Teilen fehlgeschlagen: $error';
  }

  @override
  String get reportCopied =>
      'Bericht in die Zwischenablage kopiert. Im Formular einfügen.';

  @override
  String get browserFailed => 'Der Browser konnte nicht geöffnet werden.';

  @override
  String get howTo => 'So geht es';

  @override
  String get howToText =>
      '1. \"Dateien teilen\" erstellt den Bericht und die letzte Session. Das funktioniert auch ohne Internet, zum Beispiel im Geräte-WLAN.\n2. \"GitHub-Formular öffnen\" kopiert den Bericht in die Zwischenablage und öffnet das Issue im Browser. Dafür brauchst du Internet und einen GitHub-Account.\n3. Füge den Bericht im Feld \"Device and app information\" ein, lade die geteilten Dateien hoch und beschreibe das Problem.';

  @override
  String get preview => 'Vorschau';

  @override
  String get session => 'Session';

  @override
  String willBeSent(Object name) {
    return 'Mitgesendet wird: $name';
  }

  @override
  String get noSessionToSend =>
      'Keine Session vorhanden oder das Gerät ist nicht verbunden.';

  @override
  String get shareFiles => 'Dateien teilen';

  @override
  String get openGithubForm => 'GitHub-Formular öffnen';

  @override
  String get noSupportedReleases => 'Keine unterstützten Releases gefunden.';

  @override
  String get firmwareCheckFailed => 'Firmware-Suche fehlgeschlagen.';

  @override
  String get noNewerFirmware => 'Keine neuere offizielle Firmware verfügbar.';

  @override
  String installFirmwareTitle(Object tag) {
    return 'Firmware $tag installieren?';
  }

  @override
  String get installFirmwareMessage =>
      'Der Controller lädt die Firmware über sein Heim-WLAN und startet neu. Ältere Versionen sind möglicherweise nicht mit den aktuellen Einstellungen kompatibel. Motor gestoppt und Controller eingeschaltet lassen.';

  @override
  String get install => 'Installieren';

  @override
  String get firmwareInstalled =>
      'Firmware installiert. Der Controller startet neu.';

  @override
  String get noAutoUpdate =>
      'Diese Firmware unterstützt kein automatisches Update. Öffne die manuelle Update-Seite.';

  @override
  String noControllerReply(Object error) {
    return 'Keine Antwort vom Controller ($error). Er startet eventuell neu; die installierte Version wird nach dem Verbinden erneut geprüft.';
  }

  @override
  String get manualPageFailed => 'Update-Seite konnte nicht geöffnet werden.';

  @override
  String get controllerFirmware => 'Controller-Firmware';

  @override
  String get installed => 'Installiert';

  @override
  String get firmwareInstalling => 'Firmware wird geladen und installiert …';

  @override
  String get searching => 'Suche läuft …';

  @override
  String get checkFirmware => 'Nach Firmware suchen';

  @override
  String installFirmwareTag(Object tag) {
    return 'Firmware $tag installieren';
  }

  @override
  String get stopMotorFirst => 'Motor zuerst stoppen.';

  @override
  String get loadOtherFirmware => 'Andere Firmware-Versionen laden';

  @override
  String get firmwareVersion => 'Firmware-Version';

  @override
  String get prerelease => 'Vorabversion';

  @override
  String get installSelectedFirmware => 'Ausgewählte Firmware installieren';

  @override
  String get useManualPage =>
      'Für diese Version die manuelle Update-Seite verwenden.';

  @override
  String get openManualPage => 'Manuelle Update-Seite öffnen';

  @override
  String get passwordRequired =>
      'Passwort erforderlich – dieses WLAN ist verschlüsselt';

  @override
  String get passwordTooShort => 'WPA2-Passwörter haben mindestens 8 Zeichen';

  @override
  String get wifiDialogTitle => 'WLAN des DPV einrichten';

  @override
  String get wifiDialogText =>
      'Wähle das WLAN deines DPV und gib das Passwort ein. Die App merkt es sich und verbindet sich künftig selbst.';

  @override
  String get foundNetworks => 'Gefundene Netzwerke';

  @override
  String get scanAgain => 'Neu suchen';

  @override
  String get scanNotPossible =>
      'Suche nicht möglich (Standortberechtigung?). Name bitte unten eintragen.';

  @override
  String get noNetworks =>
      'Keine Netzwerke gefunden. Name bitte unten eintragen.';

  @override
  String get wifiName => 'WLAN-Name (SSID)';

  @override
  String get password => 'Passwort';

  @override
  String get passwordOpen => 'Passwort (offenes WLAN, leer lassen)';

  @override
  String get groupBlocking => 'Blockiererkennung';

  @override
  String get groupLedBar => 'LED-Leiste';

  @override
  String get groupDeviceAp => 'Gerät-WLAN (Access Point)';

  @override
  String get groupStation => 'Heimnetz (Station)';

  @override
  String get groupSystem => 'System';

  @override
  String get speedSteps => 'Geschwindigkeitsstufen';

  @override
  String get minSpeed => 'Minimale Geschwindigkeit (Anteil)';

  @override
  String get maxRpm => 'Maximale Drehzahl';

  @override
  String get maxBatteryCurrent => 'Max. Batteriestrom';

  @override
  String get speedUpTime => 'Beschleunigungszeit';

  @override
  String get speedDownTime => 'Bremszeit';

  @override
  String get maxOverload => 'Max. Überlastzeit';

  @override
  String get standbyAfter => 'Standby nach';

  @override
  String get jamMin => 'Jam-Minimum';

  @override
  String get jamThreshold => 'Jam-Schwelle';

  @override
  String get cellsInSeries => 'Zellen in Serie';

  @override
  String get ledCount => 'Anzahl LEDs';

  @override
  String get brightness => 'Helligkeit';

  @override
  String get brightnessSecond => 'Helligkeit (zweite Stufe)';

  @override
  String get pwmFrequency => 'PWM-Frequenz';

  @override
  String get staSsid => 'SSID (leer = aus)';

  @override
  String get apAutoOff => 'WLAN automatisch aus nach (0 = nie)';

  @override
  String get apKeepOn => 'Access Point auch mit Heimnetz aktiv lassen';

  @override
  String get logLevel => 'Log-Level (0 Fehler, 1 Info, 2 Debug)';

  @override
  String get blinkStart => 'Standby-Blinken ab';

  @override
  String get blinkDuration => 'Standby-Blinken Dauer';

  @override
  String get humidityWarn => 'Feuchte-Warnung ab (0 = aus, sonst 50–95)';

  @override
  String get humidityDelay => 'Feuchte-Warnung Verzögerung';

  @override
  String get beeperEnabled => 'Piepser aktiv';

  @override
  String get savedRestart =>
      'Gespeichert. WLAN-Änderungen gelten nach einem Neustart des Geräts.';

  @override
  String get settingsSaved => 'Einstellungen gespeichert';

  @override
  String get factoryTitle => 'Werkseinstellungen?';

  @override
  String get factoryMessage =>
      'Alle Einstellungen des Geräts werden zurückgesetzt.';

  @override
  String get factoryDone => 'Werkseinstellungen wiederhergestellt';

  @override
  String get integerRequired => 'Ganzzahl erforderlich';

  @override
  String get humidityRange => '0 (aus) oder 50 – 95';

  @override
  String atLeast(Object value) {
    return 'Mindestens $value';
  }

  @override
  String atMost(Object value) {
    return 'Höchstens $value';
  }

  @override
  String get numberRequired => 'Zahl erforderlich';

  @override
  String maxChars(Object count) {
    return 'Höchstens $count Zeichen';
  }

  @override
  String get loadSettings => 'Einstellungen laden';

  @override
  String get connectToEdit => 'Verbinden, um Einstellungen zu bearbeiten.';

  @override
  String get saveToDevice => 'Auf Gerät speichern';

  @override
  String get reloadFromDevice => 'Vom Gerät neu laden';

  @override
  String get factorySettings => 'Werkseinstellungen';

  @override
  String get ledBarZeroNote =>
      'Bei 0 % sind die optischen Leck- und Feuchtewarnungen aus.';

  @override
  String sliderOutOfRange(Object value) {
    return 'Der vorhandene Wert $value liegt über dem Reglerbereich und bleibt erhalten, bis der Regler verändert wird.';
  }

  @override
  String lampLevels(Object count) {
    return 'Stufen inkl. „Aus“: $count';
  }

  @override
  String lampBrightness(Object level) {
    return 'Helligkeit Stufe $level';
  }

  @override
  String get scanUnavailable =>
      'WLAN-Suche nicht möglich. Verbindung bei Bedarf manuell starten.';

  @override
  String wifiNotFound(Object ssid) {
    return 'WLAN $ssid nicht gefunden. Verbindung bei Bedarf manuell starten.';
  }

  @override
  String wifiJoinFailed(Object ssid) {
    return 'WLAN $ssid konnte nicht verbunden werden';
  }

  @override
  String wifiJoinHint(Object ssid) {
    return 'Verbindung mit \"$ssid\" fehlgeschlagen. Name und Passwort prüfen.';
  }

  @override
  String get firmwareUpdateRunning => 'Firmware-Update läuft.';

  @override
  String get connectionChanged => 'Die Geräteverbindung hat sich geändert.';

  @override
  String get addressChanged => 'Die Geräteadresse hat sich geändert.';

  @override
  String timeout(Object host) {
    return 'Timeout: $host antwortet nicht';
  }

  @override
  String noConnectionTo(Object host, Object error) {
    return 'Keine Verbindung zu $host ($error)';
  }

  @override
  String connectionError(Object error) {
    return 'Verbindungsfehler: $error';
  }

  @override
  String get invalidReply => 'Ungültige Antwort vom Gerät';

  @override
  String get actionFailed => 'Aktion fehlgeschlagen';

  @override
  String get notDpvDevice => 'Kein DPVControl-Gerät';

  @override
  String sessionUnavailable(Object status) {
    return 'Session nicht verfügbar (HTTP $status)';
  }

  @override
  String get noDataRecorded => 'Noch keine Daten aufgezeichnet.';

  @override
  String get updateNotConfirmed => 'Das Gerät hat das Update nicht bestätigt.';

  @override
  String get errorFirmwarePage =>
      'Die Adresse der Firmware-Update-Seite ist ungültig.';

  @override
  String get errorRepository =>
      'Das GitHub-Repository für App-Updates ist ungültig.';

  @override
  String get errorNoInternet =>
      'Für App-Updates ist eine Internetverbindung erforderlich.';

  @override
  String get errorNoRelease =>
      'Kein öffentliches App-Release auf GitHub gefunden.';

  @override
  String errorReleaseHttp(Object status) {
    return 'GitHub-Updateprüfung fehlgeschlagen (HTTP $status).';
  }

  @override
  String get errorInvalidApk =>
      'Das GitHub-Release enthält keine gültige Update-APK.';

  @override
  String get errorRedirect =>
      'Die APK wurde auf eine unerwartete Adresse umgeleitet.';

  @override
  String get errorIncomplete =>
      'Der APK-Download ist unvollständig oder ungültig.';

  @override
  String get errorLocation =>
      'GitHub lieferte eine ungültige Download-Adresse.';

  @override
  String errorDownloadHttp(Object status) {
    return 'APK-Download fehlgeschlagen (HTTP $status).';
  }

  @override
  String get errorTooManyRedirects =>
      'GitHub hat zu oft beim APK-Download umgeleitet.';

  @override
  String get errorNotNewer => 'Die APK ist kein neueres Update für diese App.';

  @override
  String get errorActivityClosed =>
      'Öffne DPVControl erneut, um das Update zu installieren.';

  @override
  String get errorActivityUnavailable =>
      'Android konnte die Seite oder den Dialog nicht öffnen.';

  @override
  String get errorActivityBlocked =>
      'Android erlaubt das Öffnen dieser Seite oder dieses Dialogs nicht.';

  @override
  String get errorUpdateIo =>
      'Update konnte nicht geladen oder gespeichert werden. Erneut versuchen.';
}
