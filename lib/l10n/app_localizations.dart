import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @language.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get language;

  /// No description provided for @titleRemote.
  ///
  /// In de, this message translates to:
  /// **'Fernbedienung'**
  String get titleRemote;

  /// No description provided for @titleData.
  ///
  /// In de, this message translates to:
  /// **'Daten'**
  String get titleData;

  /// No description provided for @titleSettings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get titleSettings;

  /// No description provided for @navStatus.
  ///
  /// In de, this message translates to:
  /// **'Status'**
  String get navStatus;

  /// No description provided for @navRemote.
  ///
  /// In de, this message translates to:
  /// **'Remote'**
  String get navRemote;

  /// No description provided for @navSessions.
  ///
  /// In de, this message translates to:
  /// **'Sessions'**
  String get navSessions;

  /// No description provided for @navSetup.
  ///
  /// In de, this message translates to:
  /// **'Setup'**
  String get navSetup;

  /// No description provided for @navInfo.
  ///
  /// In de, this message translates to:
  /// **'Info'**
  String get navInfo;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @reset.
  ///
  /// In de, this message translates to:
  /// **'Zurücksetzen'**
  String get reset;

  /// No description provided for @start.
  ///
  /// In de, this message translates to:
  /// **'Starten'**
  String get start;

  /// No description provided for @delete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get delete;

  /// No description provided for @refresh.
  ///
  /// In de, this message translates to:
  /// **'Aktualisieren'**
  String get refresh;

  /// No description provided for @update.
  ///
  /// In de, this message translates to:
  /// **'Aktualisieren'**
  String get update;

  /// No description provided for @reload.
  ///
  /// In de, this message translates to:
  /// **'Neu laden'**
  String get reload;

  /// No description provided for @retry.
  ///
  /// In de, this message translates to:
  /// **'Erneut'**
  String get retry;

  /// No description provided for @later.
  ///
  /// In de, this message translates to:
  /// **'Später'**
  String get later;

  /// No description provided for @saveAndConnect.
  ///
  /// In de, this message translates to:
  /// **'Speichern und verbinden'**
  String get saveAndConnect;

  /// No description provided for @connectingWifi.
  ///
  /// In de, this message translates to:
  /// **'Verbinde mit WLAN {ssid} – ggf. im Systemdialog bestätigen …'**
  String connectingWifi(Object ssid);

  /// No description provided for @connectingTo.
  ///
  /// In de, this message translates to:
  /// **'Verbinde mit {url} …'**
  String connectingTo(Object url);

  /// No description provided for @notConnectedTo.
  ///
  /// In de, this message translates to:
  /// **'Nicht verbunden mit {url}. Mit dem DPV-WLAN verbinden (Standard: DPVControl).'**
  String notConnectedTo(Object url);

  /// No description provided for @noNewerAppVersion.
  ///
  /// In de, this message translates to:
  /// **'Keine neuere App-Version mit APK verfügbar.'**
  String get noNewerAppVersion;

  /// No description provided for @updateCheckFailed.
  ///
  /// In de, this message translates to:
  /// **'Update-Prüfung fehlgeschlagen.'**
  String get updateCheckFailed;

  /// No description provided for @invalidReleaseData.
  ///
  /// In de, this message translates to:
  /// **'GitHub hat ungültige Release-Daten geliefert.'**
  String get invalidReleaseData;

  /// No description provided for @allowInstall.
  ///
  /// In de, this message translates to:
  /// **'Erlaube die Installation für DPVControl. Kehre danach zur App zurück und tippe erneut auf „Aktualisieren“.'**
  String get allowInstall;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In de, this message translates to:
  /// **'Update konnte nicht geladen werden.'**
  String get updateDownloadFailed;

  /// No description provided for @appUpdates.
  ///
  /// In de, this message translates to:
  /// **'App-Updates'**
  String get appUpdates;

  /// No description provided for @appVersion.
  ///
  /// In de, this message translates to:
  /// **'App-Version'**
  String get appVersion;

  /// No description provided for @checkingUpdates.
  ///
  /// In de, this message translates to:
  /// **'Suche nach Updates …'**
  String get checkingUpdates;

  /// No description provided for @checkUpdates.
  ///
  /// In de, this message translates to:
  /// **'Nach Updates suchen'**
  String get checkUpdates;

  /// No description provided for @updateLoading.
  ///
  /// In de, this message translates to:
  /// **'DPVControl {version} wird geladen …'**
  String updateLoading(Object version);

  /// No description provided for @updateAvailable.
  ///
  /// In de, this message translates to:
  /// **'DPVControl {version} ist verfügbar.'**
  String updateAvailable(Object version);

  /// No description provided for @leakTitle.
  ///
  /// In de, this message translates to:
  /// **'Wassereinbruch!'**
  String get leakTitle;

  /// No description provided for @leakFront.
  ///
  /// In de, this message translates to:
  /// **'Sensor vorne meldet Wasser'**
  String get leakFront;

  /// No description provided for @leakBack.
  ///
  /// In de, this message translates to:
  /// **'Sensor hinten meldet Wasser'**
  String get leakBack;

  /// No description provided for @alarmStoredFront.
  ///
  /// In de, this message translates to:
  /// **'Gespeicherter Alarm: vorne'**
  String get alarmStoredFront;

  /// No description provided for @alarmStoredBack.
  ///
  /// In de, this message translates to:
  /// **'Gespeicherter Alarm: hinten'**
  String get alarmStoredBack;

  /// No description provided for @alarmStored.
  ///
  /// In de, this message translates to:
  /// **'Gespeicherter Alarm'**
  String get alarmStored;

  /// No description provided for @resetAlarmTitle.
  ///
  /// In de, this message translates to:
  /// **'Alarm zurücksetzen?'**
  String get resetAlarmTitle;

  /// No description provided for @resetAlarmMessage.
  ///
  /// In de, this message translates to:
  /// **'Nur zurücksetzen, wenn das Gehäuse geprüft und trocken ist.'**
  String get resetAlarmMessage;

  /// No description provided for @leakAlarmResetDone.
  ///
  /// In de, this message translates to:
  /// **'Leckalarm zurückgesetzt'**
  String get leakAlarmResetDone;

  /// No description provided for @resetLeakAlarm.
  ///
  /// In de, this message translates to:
  /// **'Leckalarm zurücksetzen'**
  String get resetLeakAlarm;

  /// No description provided for @highHumidity.
  ///
  /// In de, this message translates to:
  /// **'Hohe Luftfeuchtigkeit'**
  String get highHumidity;

  /// No description provided for @highHumidityText.
  ///
  /// In de, this message translates to:
  /// **'Feuchtigkeit im Gehäuse über dem Warnwert. Gehäuse prüfen.'**
  String get highHumidityText;

  /// No description provided for @loggingPaused.
  ///
  /// In de, this message translates to:
  /// **'Aufzeichnung pausiert'**
  String get loggingPaused;

  /// No description provided for @loggingPausedText.
  ///
  /// In de, this message translates to:
  /// **'Gerätespeicher voll oder nicht verfügbar. Alte Sessions löschen.'**
  String get loggingPausedText;

  /// No description provided for @battery.
  ///
  /// In de, this message translates to:
  /// **'Akku'**
  String get battery;

  /// No description provided for @voltage.
  ///
  /// In de, this message translates to:
  /// **'Spannung'**
  String get voltage;

  /// No description provided for @inputCurrent.
  ///
  /// In de, this message translates to:
  /// **'Eingangsstrom'**
  String get inputCurrent;

  /// No description provided for @drive.
  ///
  /// In de, this message translates to:
  /// **'Antrieb'**
  String get drive;

  /// No description provided for @running.
  ///
  /// In de, this message translates to:
  /// **'läuft'**
  String get running;

  /// No description provided for @off.
  ///
  /// In de, this message translates to:
  /// **'aus'**
  String get off;

  /// No description provided for @on.
  ///
  /// In de, this message translates to:
  /// **'an'**
  String get on;

  /// No description provided for @speed.
  ///
  /// In de, this message translates to:
  /// **'Drehzahl'**
  String get speed;

  /// No description provided for @dutyCycle.
  ///
  /// In de, this message translates to:
  /// **'Duty-Cycle'**
  String get dutyCycle;

  /// No description provided for @motorCurrent.
  ///
  /// In de, this message translates to:
  /// **'Motorstrom'**
  String get motorCurrent;

  /// No description provided for @motorTemperature.
  ///
  /// In de, this message translates to:
  /// **'Motortemperatur'**
  String get motorTemperature;

  /// No description provided for @mosfetTemperature.
  ///
  /// In de, this message translates to:
  /// **'MOSFET-Temperatur'**
  String get mosfetTemperature;

  /// No description provided for @device.
  ///
  /// In de, this message translates to:
  /// **'Gerät'**
  String get device;

  /// No description provided for @lamp.
  ///
  /// In de, this message translates to:
  /// **'Lampe'**
  String get lamp;

  /// No description provided for @lampLevelOf.
  ///
  /// In de, this message translates to:
  /// **'Stufe {level} / {max}'**
  String lampLevelOf(Object level, Object max);

  /// No description provided for @beeper.
  ///
  /// In de, this message translates to:
  /// **'Piepser'**
  String get beeper;

  /// No description provided for @waterSensors.
  ///
  /// In de, this message translates to:
  /// **'Wassersensor vorne / hinten'**
  String get waterSensors;

  /// No description provided for @wet.
  ///
  /// In de, this message translates to:
  /// **'NASS'**
  String get wet;

  /// No description provided for @dry.
  ///
  /// In de, this message translates to:
  /// **'trocken'**
  String get dry;

  /// No description provided for @environment.
  ///
  /// In de, this message translates to:
  /// **'Umgebung'**
  String get environment;

  /// No description provided for @totalUptime.
  ///
  /// In de, this message translates to:
  /// **'Betriebszeit gesamt'**
  String get totalUptime;

  /// No description provided for @deviceStorage.
  ///
  /// In de, this message translates to:
  /// **'Gerätespeicher'**
  String get deviceStorage;

  /// No description provided for @storageUsed.
  ///
  /// In de, this message translates to:
  /// **'{used} von {total} belegt'**
  String storageUsed(Object used, Object total);

  /// No description provided for @motorStop.
  ///
  /// In de, this message translates to:
  /// **'MOTOR STOPP'**
  String get motorStop;

  /// No description provided for @motor.
  ///
  /// In de, this message translates to:
  /// **'Motor'**
  String get motor;

  /// No description provided for @slower.
  ///
  /// In de, this message translates to:
  /// **'Langsamer'**
  String get slower;

  /// No description provided for @faster.
  ///
  /// In de, this message translates to:
  /// **'Schneller'**
  String get faster;

  /// No description provided for @setSpeed.
  ///
  /// In de, this message translates to:
  /// **'Geschwindigkeit setzen ({percent} %)'**
  String setSpeed(Object percent);

  /// No description provided for @startMotorPercent.
  ///
  /// In de, this message translates to:
  /// **'Motor starten ({percent} %)'**
  String startMotorPercent(Object percent);

  /// No description provided for @startMotorTitle.
  ///
  /// In de, this message translates to:
  /// **'Motor starten?'**
  String get startMotorTitle;

  /// No description provided for @startMotorMessage.
  ///
  /// In de, this message translates to:
  /// **'Der Antrieb startet mit {percent} %. Sicherstellen, dass der Propeller frei ist.'**
  String startMotorMessage(Object percent);

  /// No description provided for @lampOff.
  ///
  /// In de, this message translates to:
  /// **'Aus'**
  String get lampOff;

  /// No description provided for @lampLevel.
  ///
  /// In de, this message translates to:
  /// **'Stufe {level}'**
  String lampLevel(Object level);

  /// No description provided for @beeping.
  ///
  /// In de, this message translates to:
  /// **'piept gerade'**
  String get beeping;

  /// No description provided for @beeperSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Signaltöne des Geräts'**
  String get beeperSubtitle;

  /// No description provided for @livePoints.
  ///
  /// In de, this message translates to:
  /// **'{count} Messpunkte (live, ca. 1 pro Sekunde)'**
  String livePoints(Object count);

  /// No description provided for @noConnectionLast.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung – letzte Messwerte'**
  String get noConnectionLast;

  /// No description provided for @notEnoughData.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht genug Daten für Diagramme.'**
  String get notEnoughData;

  /// No description provided for @stateOfCharge.
  ///
  /// In de, this message translates to:
  /// **'Ladezustand'**
  String get stateOfCharge;

  /// No description provided for @current.
  ///
  /// In de, this message translates to:
  /// **'Strom'**
  String get current;

  /// No description provided for @input.
  ///
  /// In de, this message translates to:
  /// **'Eingang'**
  String get input;

  /// No description provided for @temperatures.
  ///
  /// In de, this message translates to:
  /// **'Temperaturen'**
  String get temperatures;

  /// No description provided for @noData.
  ///
  /// In de, this message translates to:
  /// **'Keine Daten'**
  String get noData;

  /// No description provided for @deleteAllTitle.
  ///
  /// In de, this message translates to:
  /// **'Alle Sessions löschen?'**
  String get deleteAllTitle;

  /// No description provided for @deleteAllMessage.
  ///
  /// In de, this message translates to:
  /// **'Alle aufgezeichneten Sessions auf dem Gerät werden unwiderruflich gelöscht.'**
  String get deleteAllMessage;

  /// No description provided for @sessionsDeleted.
  ///
  /// In de, this message translates to:
  /// **'{count} Sessions gelöscht'**
  String sessionsDeleted(Object count);

  /// No description provided for @connectToLoadSessions.
  ///
  /// In de, this message translates to:
  /// **'Verbinden, um Sessions zu laden.'**
  String get connectToLoadSessions;

  /// No description provided for @noSessions.
  ///
  /// In de, this message translates to:
  /// **'Keine Sessions auf dem Gerät.'**
  String get noSessions;

  /// No description provided for @deleteAll.
  ///
  /// In de, this message translates to:
  /// **'Alle löschen'**
  String get deleteAll;

  /// No description provided for @parts.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Teil} other{{count} Teile}}'**
  String parts(int count);

  /// No description provided for @dataPointsParts.
  ///
  /// In de, this message translates to:
  /// **'{count} Messpunkte · {parts}'**
  String dataPointsParts(Object count, Object parts);

  /// No description provided for @truncated.
  ///
  /// In de, this message translates to:
  /// **'gekürzt'**
  String get truncated;

  /// No description provided for @exportFailed.
  ///
  /// In de, this message translates to:
  /// **'Export fehlgeschlagen: {error}'**
  String exportFailed(Object error);

  /// No description provided for @shareCsv.
  ///
  /// In de, this message translates to:
  /// **'CSV teilen'**
  String get shareCsv;

  /// No description provided for @summary.
  ///
  /// In de, this message translates to:
  /// **'Zusammenfassung'**
  String get summary;

  /// No description provided for @duration.
  ///
  /// In de, this message translates to:
  /// **'Dauer'**
  String get duration;

  /// No description provided for @pointsTotalChart.
  ///
  /// In de, this message translates to:
  /// **'Messpunkte (gesamt / im Diagramm)'**
  String get pointsTotalChart;

  /// No description provided for @batteryStartEnd.
  ///
  /// In de, this message translates to:
  /// **'Akku Start → Ende'**
  String get batteryStartEnd;

  /// No description provided for @maxInputCurrent.
  ///
  /// In de, this message translates to:
  /// **'Max. Eingangsstrom (im Diagramm)'**
  String get maxInputCurrent;

  /// No description provided for @maxMotorTemperature.
  ///
  /// In de, this message translates to:
  /// **'Max. Motortemperatur (im Diagramm)'**
  String get maxMotorTemperature;

  /// No description provided for @rebootTitle.
  ///
  /// In de, this message translates to:
  /// **'Gerät neu starten?'**
  String get rebootTitle;

  /// No description provided for @rebootMessage.
  ///
  /// In de, this message translates to:
  /// **'Der ESP32 startet neu und ist ca. 30 Sekunden nicht erreichbar. Der Motor wird gestoppt.'**
  String get rebootMessage;

  /// No description provided for @restart.
  ///
  /// In de, this message translates to:
  /// **'Neustart'**
  String get restart;

  /// No description provided for @rebootDone.
  ///
  /// In de, this message translates to:
  /// **'Neustart ausgelöst'**
  String get rebootDone;

  /// No description provided for @bridgeTitle.
  ///
  /// In de, this message translates to:
  /// **'VESC-Bridge starten?'**
  String get bridgeTitle;

  /// No description provided for @bridgeMessage.
  ///
  /// In de, this message translates to:
  /// **'Das Gerät startet im Bridge-Modus neu (nur WLAN + VESC-Durchleitung, TCP-Port 65102). Motorsteuerung, Tasten und Aufzeichnung sind dann inaktiv. Aus- und wieder Einschalten kehrt zur normalen Firmware zurück.'**
  String get bridgeMessage;

  /// No description provided for @bridgeStarting.
  ///
  /// In de, this message translates to:
  /// **'VESC-Bridge startet: {address}'**
  String bridgeStarting(Object address);

  /// No description provided for @motorRunningStopFirst.
  ///
  /// In de, this message translates to:
  /// **'Motor läuft – zuerst stoppen.'**
  String get motorRunningStopFirst;

  /// No description provided for @connection.
  ///
  /// In de, this message translates to:
  /// **'Verbindung'**
  String get connection;

  /// No description provided for @homeAddressLabel.
  ///
  /// In de, this message translates to:
  /// **'Heimnetz-IP oder Geräteadresse'**
  String get homeAddressLabel;

  /// No description provided for @homeAddressHelper.
  ///
  /// In de, this message translates to:
  /// **'Leer lassen, wenn nur das Geräte-WLAN genutzt wird.'**
  String get homeAddressHelper;

  /// No description provided for @savedHome.
  ///
  /// In de, this message translates to:
  /// **'Gespeichertes Heimnetz: {url}'**
  String savedHome(Object url);

  /// No description provided for @notConfigured.
  ///
  /// In de, this message translates to:
  /// **'nicht eingerichtet'**
  String get notConfigured;

  /// No description provided for @homePreferred.
  ///
  /// In de, this message translates to:
  /// **'Heimnetz wird bevorzugt; sonst wird das Geräte-WLAN verwendet. Die Heimnetz-IP wird auch aus dem Gerätestatus übernommen.'**
  String get homePreferred;

  /// No description provided for @deviceWifi.
  ///
  /// In de, this message translates to:
  /// **'Gerät-WLAN'**
  String get deviceWifi;

  /// No description provided for @savedWifi.
  ///
  /// In de, this message translates to:
  /// **'Gespeichertes WLAN'**
  String get savedWifi;

  /// No description provided for @autoJoin.
  ///
  /// In de, this message translates to:
  /// **'WLAN automatisch verbinden'**
  String get autoJoin;

  /// No description provided for @autoJoinText.
  ///
  /// In de, this message translates to:
  /// **'Die App verbindet sich selbst mit dem gespeicherten WLAN.'**
  String get autoJoinText;

  /// No description provided for @changeWifi.
  ///
  /// In de, this message translates to:
  /// **'WLAN / Passwort ändern'**
  String get changeWifi;

  /// No description provided for @setupWifi.
  ///
  /// In de, this message translates to:
  /// **'WLAN einrichten'**
  String get setupWifi;

  /// No description provided for @connectedWith.
  ///
  /// In de, this message translates to:
  /// **'Verbunden mit'**
  String get connectedWith;

  /// No description provided for @uptime.
  ///
  /// In de, this message translates to:
  /// **'Laufzeit seit Start'**
  String get uptime;

  /// No description provided for @wifiMode.
  ///
  /// In de, this message translates to:
  /// **'WLAN-Modus'**
  String get wifiMode;

  /// No description provided for @accessPoint.
  ///
  /// In de, this message translates to:
  /// **'Access Point'**
  String get accessPoint;

  /// No description provided for @homeNetwork.
  ///
  /// In de, this message translates to:
  /// **'Heimnetz'**
  String get homeNetwork;

  /// No description provided for @maintenance.
  ///
  /// In de, this message translates to:
  /// **'Wartung'**
  String get maintenance;

  /// No description provided for @startBridge.
  ///
  /// In de, this message translates to:
  /// **'VESC-Bridge starten'**
  String get startBridge;

  /// No description provided for @rebootDevice.
  ///
  /// In de, this message translates to:
  /// **'Gerät neu starten'**
  String get rebootDevice;

  /// No description provided for @reportProblem.
  ///
  /// In de, this message translates to:
  /// **'Problem melden'**
  String get reportProblem;

  /// No description provided for @shareFailed.
  ///
  /// In de, this message translates to:
  /// **'Teilen fehlgeschlagen: {error}'**
  String shareFailed(Object error);

  /// No description provided for @reportCopied.
  ///
  /// In de, this message translates to:
  /// **'Bericht in die Zwischenablage kopiert. Im Formular einfügen.'**
  String get reportCopied;

  /// No description provided for @browserFailed.
  ///
  /// In de, this message translates to:
  /// **'Der Browser konnte nicht geöffnet werden.'**
  String get browserFailed;

  /// No description provided for @howTo.
  ///
  /// In de, this message translates to:
  /// **'So geht es'**
  String get howTo;

  /// No description provided for @howToText.
  ///
  /// In de, this message translates to:
  /// **'1. \"Dateien teilen\" erstellt den Bericht und die letzte Session. Das funktioniert auch ohne Internet, zum Beispiel im Geräte-WLAN.\n2. \"GitHub-Formular öffnen\" kopiert den Bericht in die Zwischenablage und öffnet das Issue im Browser. Dafür brauchst du Internet und einen GitHub-Account.\n3. Füge den Bericht im Feld \"Device and app information\" ein, lade die geteilten Dateien hoch und beschreibe das Problem.'**
  String get howToText;

  /// No description provided for @preview.
  ///
  /// In de, this message translates to:
  /// **'Vorschau'**
  String get preview;

  /// No description provided for @session.
  ///
  /// In de, this message translates to:
  /// **'Session'**
  String get session;

  /// No description provided for @willBeSent.
  ///
  /// In de, this message translates to:
  /// **'Mitgesendet wird: {name}'**
  String willBeSent(Object name);

  /// No description provided for @noSessionToSend.
  ///
  /// In de, this message translates to:
  /// **'Keine Session vorhanden oder das Gerät ist nicht verbunden.'**
  String get noSessionToSend;

  /// No description provided for @shareFiles.
  ///
  /// In de, this message translates to:
  /// **'Dateien teilen'**
  String get shareFiles;

  /// No description provided for @openGithubForm.
  ///
  /// In de, this message translates to:
  /// **'GitHub-Formular öffnen'**
  String get openGithubForm;

  /// No description provided for @noSupportedReleases.
  ///
  /// In de, this message translates to:
  /// **'Keine unterstützten Releases gefunden.'**
  String get noSupportedReleases;

  /// No description provided for @firmwareCheckFailed.
  ///
  /// In de, this message translates to:
  /// **'Firmware-Suche fehlgeschlagen.'**
  String get firmwareCheckFailed;

  /// No description provided for @noNewerFirmware.
  ///
  /// In de, this message translates to:
  /// **'Keine neuere offizielle Firmware verfügbar.'**
  String get noNewerFirmware;

  /// No description provided for @installFirmwareTitle.
  ///
  /// In de, this message translates to:
  /// **'Firmware {tag} installieren?'**
  String installFirmwareTitle(Object tag);

  /// No description provided for @installFirmwareMessage.
  ///
  /// In de, this message translates to:
  /// **'Der Controller lädt die Firmware über sein Heim-WLAN und startet neu. Ältere Versionen sind möglicherweise nicht mit den aktuellen Einstellungen kompatibel. Motor gestoppt und Controller eingeschaltet lassen.'**
  String get installFirmwareMessage;

  /// No description provided for @install.
  ///
  /// In de, this message translates to:
  /// **'Installieren'**
  String get install;

  /// No description provided for @firmwareInstalled.
  ///
  /// In de, this message translates to:
  /// **'Firmware installiert. Der Controller startet neu.'**
  String get firmwareInstalled;

  /// No description provided for @noAutoUpdate.
  ///
  /// In de, this message translates to:
  /// **'Diese Firmware unterstützt kein automatisches Update. Öffne die manuelle Update-Seite.'**
  String get noAutoUpdate;

  /// No description provided for @noControllerReply.
  ///
  /// In de, this message translates to:
  /// **'Keine Antwort vom Controller ({error}). Er startet eventuell neu; die installierte Version wird nach dem Verbinden erneut geprüft.'**
  String noControllerReply(Object error);

  /// No description provided for @manualPageFailed.
  ///
  /// In de, this message translates to:
  /// **'Update-Seite konnte nicht geöffnet werden.'**
  String get manualPageFailed;

  /// No description provided for @controllerFirmware.
  ///
  /// In de, this message translates to:
  /// **'Controller-Firmware'**
  String get controllerFirmware;

  /// No description provided for @installed.
  ///
  /// In de, this message translates to:
  /// **'Installiert'**
  String get installed;

  /// No description provided for @firmwareInstalling.
  ///
  /// In de, this message translates to:
  /// **'Firmware wird geladen und installiert …'**
  String get firmwareInstalling;

  /// No description provided for @searching.
  ///
  /// In de, this message translates to:
  /// **'Suche läuft …'**
  String get searching;

  /// No description provided for @checkFirmware.
  ///
  /// In de, this message translates to:
  /// **'Nach Firmware suchen'**
  String get checkFirmware;

  /// No description provided for @installFirmwareTag.
  ///
  /// In de, this message translates to:
  /// **'Firmware {tag} installieren'**
  String installFirmwareTag(Object tag);

  /// No description provided for @stopMotorFirst.
  ///
  /// In de, this message translates to:
  /// **'Motor zuerst stoppen.'**
  String get stopMotorFirst;

  /// No description provided for @loadOtherFirmware.
  ///
  /// In de, this message translates to:
  /// **'Andere Firmware-Versionen laden'**
  String get loadOtherFirmware;

  /// No description provided for @firmwareVersion.
  ///
  /// In de, this message translates to:
  /// **'Firmware-Version'**
  String get firmwareVersion;

  /// No description provided for @prerelease.
  ///
  /// In de, this message translates to:
  /// **'Vorabversion'**
  String get prerelease;

  /// No description provided for @installSelectedFirmware.
  ///
  /// In de, this message translates to:
  /// **'Ausgewählte Firmware installieren'**
  String get installSelectedFirmware;

  /// No description provided for @useManualPage.
  ///
  /// In de, this message translates to:
  /// **'Für diese Version die manuelle Update-Seite verwenden.'**
  String get useManualPage;

  /// No description provided for @openManualPage.
  ///
  /// In de, this message translates to:
  /// **'Manuelle Update-Seite öffnen'**
  String get openManualPage;

  /// No description provided for @passwordRequired.
  ///
  /// In de, this message translates to:
  /// **'Passwort erforderlich – dieses WLAN ist verschlüsselt'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In de, this message translates to:
  /// **'WPA2-Passwörter haben mindestens 8 Zeichen'**
  String get passwordTooShort;

  /// No description provided for @wifiDialogTitle.
  ///
  /// In de, this message translates to:
  /// **'WLAN des DPV einrichten'**
  String get wifiDialogTitle;

  /// No description provided for @wifiDialogText.
  ///
  /// In de, this message translates to:
  /// **'Wähle das WLAN deines DPV und gib das Passwort ein. Die App merkt es sich und verbindet sich künftig selbst.'**
  String get wifiDialogText;

  /// No description provided for @foundNetworks.
  ///
  /// In de, this message translates to:
  /// **'Gefundene Netzwerke'**
  String get foundNetworks;

  /// No description provided for @scanAgain.
  ///
  /// In de, this message translates to:
  /// **'Neu suchen'**
  String get scanAgain;

  /// No description provided for @scanNotPossible.
  ///
  /// In de, this message translates to:
  /// **'Suche nicht möglich (Standortberechtigung?). Name bitte unten eintragen.'**
  String get scanNotPossible;

  /// No description provided for @noNetworks.
  ///
  /// In de, this message translates to:
  /// **'Keine Netzwerke gefunden. Name bitte unten eintragen.'**
  String get noNetworks;

  /// No description provided for @wifiName.
  ///
  /// In de, this message translates to:
  /// **'WLAN-Name (SSID)'**
  String get wifiName;

  /// No description provided for @password.
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get password;

  /// No description provided for @passwordOpen.
  ///
  /// In de, this message translates to:
  /// **'Passwort (offenes WLAN, leer lassen)'**
  String get passwordOpen;

  /// No description provided for @groupBlocking.
  ///
  /// In de, this message translates to:
  /// **'Blockiererkennung'**
  String get groupBlocking;

  /// No description provided for @groupLedBar.
  ///
  /// In de, this message translates to:
  /// **'LED-Leiste'**
  String get groupLedBar;

  /// No description provided for @groupDeviceAp.
  ///
  /// In de, this message translates to:
  /// **'Gerät-WLAN (Access Point)'**
  String get groupDeviceAp;

  /// No description provided for @groupStation.
  ///
  /// In de, this message translates to:
  /// **'Heimnetz (Station)'**
  String get groupStation;

  /// No description provided for @groupSystem.
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get groupSystem;

  /// No description provided for @speedSteps.
  ///
  /// In de, this message translates to:
  /// **'Geschwindigkeitsstufen'**
  String get speedSteps;

  /// No description provided for @minSpeed.
  ///
  /// In de, this message translates to:
  /// **'Minimale Geschwindigkeit (Anteil)'**
  String get minSpeed;

  /// No description provided for @maxRpm.
  ///
  /// In de, this message translates to:
  /// **'Maximale Drehzahl'**
  String get maxRpm;

  /// No description provided for @maxBatteryCurrent.
  ///
  /// In de, this message translates to:
  /// **'Max. Batteriestrom'**
  String get maxBatteryCurrent;

  /// No description provided for @speedUpTime.
  ///
  /// In de, this message translates to:
  /// **'Beschleunigungszeit'**
  String get speedUpTime;

  /// No description provided for @speedDownTime.
  ///
  /// In de, this message translates to:
  /// **'Bremszeit'**
  String get speedDownTime;

  /// No description provided for @maxOverload.
  ///
  /// In de, this message translates to:
  /// **'Max. Überlastzeit'**
  String get maxOverload;

  /// No description provided for @standbyAfter.
  ///
  /// In de, this message translates to:
  /// **'Standby nach'**
  String get standbyAfter;

  /// No description provided for @jamMin.
  ///
  /// In de, this message translates to:
  /// **'Jam-Minimum'**
  String get jamMin;

  /// No description provided for @jamThreshold.
  ///
  /// In de, this message translates to:
  /// **'Jam-Schwelle'**
  String get jamThreshold;

  /// No description provided for @cellsInSeries.
  ///
  /// In de, this message translates to:
  /// **'Zellen in Serie'**
  String get cellsInSeries;

  /// No description provided for @ledCount.
  ///
  /// In de, this message translates to:
  /// **'Anzahl LEDs'**
  String get ledCount;

  /// No description provided for @brightness.
  ///
  /// In de, this message translates to:
  /// **'Helligkeit'**
  String get brightness;

  /// No description provided for @brightnessSecond.
  ///
  /// In de, this message translates to:
  /// **'Helligkeit (zweite Stufe)'**
  String get brightnessSecond;

  /// No description provided for @pwmFrequency.
  ///
  /// In de, this message translates to:
  /// **'PWM-Frequenz'**
  String get pwmFrequency;

  /// No description provided for @staSsid.
  ///
  /// In de, this message translates to:
  /// **'SSID (leer = aus)'**
  String get staSsid;

  /// No description provided for @apAutoOff.
  ///
  /// In de, this message translates to:
  /// **'WLAN automatisch aus nach (0 = nie)'**
  String get apAutoOff;

  /// No description provided for @apKeepOn.
  ///
  /// In de, this message translates to:
  /// **'Access Point auch mit Heimnetz aktiv lassen'**
  String get apKeepOn;

  /// No description provided for @logLevel.
  ///
  /// In de, this message translates to:
  /// **'Log-Level (0 Fehler, 1 Info, 2 Debug)'**
  String get logLevel;

  /// No description provided for @blinkStart.
  ///
  /// In de, this message translates to:
  /// **'Standby-Blinken ab'**
  String get blinkStart;

  /// No description provided for @blinkDuration.
  ///
  /// In de, this message translates to:
  /// **'Standby-Blinken Dauer'**
  String get blinkDuration;

  /// No description provided for @humidityWarn.
  ///
  /// In de, this message translates to:
  /// **'Feuchte-Warnung ab (0 = aus, sonst 50–95)'**
  String get humidityWarn;

  /// No description provided for @humidityDelay.
  ///
  /// In de, this message translates to:
  /// **'Feuchte-Warnung Verzögerung'**
  String get humidityDelay;

  /// No description provided for @beeperEnabled.
  ///
  /// In de, this message translates to:
  /// **'Piepser aktiv'**
  String get beeperEnabled;

  /// No description provided for @savedRestart.
  ///
  /// In de, this message translates to:
  /// **'Gespeichert. WLAN-Änderungen gelten nach einem Neustart des Geräts.'**
  String get savedRestart;

  /// No description provided for @settingsSaved.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen gespeichert'**
  String get settingsSaved;

  /// No description provided for @factoryTitle.
  ///
  /// In de, this message translates to:
  /// **'Werkseinstellungen?'**
  String get factoryTitle;

  /// No description provided for @factoryMessage.
  ///
  /// In de, this message translates to:
  /// **'Alle Einstellungen des Geräts werden zurückgesetzt.'**
  String get factoryMessage;

  /// No description provided for @factoryDone.
  ///
  /// In de, this message translates to:
  /// **'Werkseinstellungen wiederhergestellt'**
  String get factoryDone;

  /// No description provided for @integerRequired.
  ///
  /// In de, this message translates to:
  /// **'Ganzzahl erforderlich'**
  String get integerRequired;

  /// No description provided for @humidityRange.
  ///
  /// In de, this message translates to:
  /// **'0 (aus) oder 50 – 95'**
  String get humidityRange;

  /// No description provided for @atLeast.
  ///
  /// In de, this message translates to:
  /// **'Mindestens {value}'**
  String atLeast(Object value);

  /// No description provided for @atMost.
  ///
  /// In de, this message translates to:
  /// **'Höchstens {value}'**
  String atMost(Object value);

  /// No description provided for @numberRequired.
  ///
  /// In de, this message translates to:
  /// **'Zahl erforderlich'**
  String get numberRequired;

  /// No description provided for @maxChars.
  ///
  /// In de, this message translates to:
  /// **'Höchstens {count} Zeichen'**
  String maxChars(Object count);

  /// No description provided for @loadSettings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen laden'**
  String get loadSettings;

  /// No description provided for @connectToEdit.
  ///
  /// In de, this message translates to:
  /// **'Verbinden, um Einstellungen zu bearbeiten.'**
  String get connectToEdit;

  /// No description provided for @saveToDevice.
  ///
  /// In de, this message translates to:
  /// **'Auf Gerät speichern'**
  String get saveToDevice;

  /// No description provided for @reloadFromDevice.
  ///
  /// In de, this message translates to:
  /// **'Vom Gerät neu laden'**
  String get reloadFromDevice;

  /// No description provided for @factorySettings.
  ///
  /// In de, this message translates to:
  /// **'Werkseinstellungen'**
  String get factorySettings;

  /// No description provided for @ledBarZeroNote.
  ///
  /// In de, this message translates to:
  /// **'Bei 0 % sind die optischen Leck- und Feuchtewarnungen aus.'**
  String get ledBarZeroNote;

  /// No description provided for @sliderOutOfRange.
  ///
  /// In de, this message translates to:
  /// **'Der vorhandene Wert {value} liegt über dem Reglerbereich und bleibt erhalten, bis der Regler verändert wird.'**
  String sliderOutOfRange(Object value);

  /// No description provided for @lampLevels.
  ///
  /// In de, this message translates to:
  /// **'Stufen inkl. „Aus“: {count}'**
  String lampLevels(Object count);

  /// No description provided for @lampBrightness.
  ///
  /// In de, this message translates to:
  /// **'Helligkeit Stufe {level}'**
  String lampBrightness(Object level);

  /// No description provided for @scanUnavailable.
  ///
  /// In de, this message translates to:
  /// **'WLAN-Suche nicht möglich. Verbindung bei Bedarf manuell starten.'**
  String get scanUnavailable;

  /// No description provided for @wifiNotFound.
  ///
  /// In de, this message translates to:
  /// **'WLAN {ssid} nicht gefunden. Verbindung bei Bedarf manuell starten.'**
  String wifiNotFound(Object ssid);

  /// No description provided for @wifiJoinFailed.
  ///
  /// In de, this message translates to:
  /// **'WLAN {ssid} konnte nicht verbunden werden'**
  String wifiJoinFailed(Object ssid);

  /// No description provided for @wifiJoinHint.
  ///
  /// In de, this message translates to:
  /// **'Verbindung mit \"{ssid}\" fehlgeschlagen. Name und Passwort prüfen.'**
  String wifiJoinHint(Object ssid);

  /// No description provided for @firmwareUpdateRunning.
  ///
  /// In de, this message translates to:
  /// **'Firmware-Update läuft.'**
  String get firmwareUpdateRunning;

  /// No description provided for @connectionChanged.
  ///
  /// In de, this message translates to:
  /// **'Die Geräteverbindung hat sich geändert.'**
  String get connectionChanged;

  /// No description provided for @addressChanged.
  ///
  /// In de, this message translates to:
  /// **'Die Geräteadresse hat sich geändert.'**
  String get addressChanged;

  /// No description provided for @timeout.
  ///
  /// In de, this message translates to:
  /// **'Timeout: {host} antwortet nicht'**
  String timeout(Object host);

  /// No description provided for @noConnectionTo.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung zu {host} ({error})'**
  String noConnectionTo(Object host, Object error);

  /// No description provided for @connectionError.
  ///
  /// In de, this message translates to:
  /// **'Verbindungsfehler: {error}'**
  String connectionError(Object error);

  /// No description provided for @invalidReply.
  ///
  /// In de, this message translates to:
  /// **'Ungültige Antwort vom Gerät'**
  String get invalidReply;

  /// No description provided for @actionFailed.
  ///
  /// In de, this message translates to:
  /// **'Aktion fehlgeschlagen'**
  String get actionFailed;

  /// No description provided for @notDpvDevice.
  ///
  /// In de, this message translates to:
  /// **'Kein DPVControl-Gerät'**
  String get notDpvDevice;

  /// No description provided for @sessionUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Session nicht verfügbar (HTTP {status})'**
  String sessionUnavailable(Object status);

  /// No description provided for @noDataRecorded.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Daten aufgezeichnet.'**
  String get noDataRecorded;

  /// No description provided for @updateNotConfirmed.
  ///
  /// In de, this message translates to:
  /// **'Das Gerät hat das Update nicht bestätigt.'**
  String get updateNotConfirmed;

  /// No description provided for @errorFirmwarePage.
  ///
  /// In de, this message translates to:
  /// **'Die Adresse der Firmware-Update-Seite ist ungültig.'**
  String get errorFirmwarePage;

  /// No description provided for @errorRepository.
  ///
  /// In de, this message translates to:
  /// **'Das GitHub-Repository für App-Updates ist ungültig.'**
  String get errorRepository;

  /// No description provided for @errorNoInternet.
  ///
  /// In de, this message translates to:
  /// **'Für App-Updates ist eine Internetverbindung erforderlich.'**
  String get errorNoInternet;

  /// No description provided for @errorNoRelease.
  ///
  /// In de, this message translates to:
  /// **'Kein öffentliches App-Release auf GitHub gefunden.'**
  String get errorNoRelease;

  /// No description provided for @errorReleaseHttp.
  ///
  /// In de, this message translates to:
  /// **'GitHub-Updateprüfung fehlgeschlagen (HTTP {status}).'**
  String errorReleaseHttp(Object status);

  /// No description provided for @errorInvalidApk.
  ///
  /// In de, this message translates to:
  /// **'Das GitHub-Release enthält keine gültige Update-APK.'**
  String get errorInvalidApk;

  /// No description provided for @errorRedirect.
  ///
  /// In de, this message translates to:
  /// **'Die APK wurde auf eine unerwartete Adresse umgeleitet.'**
  String get errorRedirect;

  /// No description provided for @errorIncomplete.
  ///
  /// In de, this message translates to:
  /// **'Der APK-Download ist unvollständig oder ungültig.'**
  String get errorIncomplete;

  /// No description provided for @errorLocation.
  ///
  /// In de, this message translates to:
  /// **'GitHub lieferte eine ungültige Download-Adresse.'**
  String get errorLocation;

  /// No description provided for @errorDownloadHttp.
  ///
  /// In de, this message translates to:
  /// **'APK-Download fehlgeschlagen (HTTP {status}).'**
  String errorDownloadHttp(Object status);

  /// No description provided for @errorTooManyRedirects.
  ///
  /// In de, this message translates to:
  /// **'GitHub hat zu oft beim APK-Download umgeleitet.'**
  String get errorTooManyRedirects;

  /// No description provided for @errorNotNewer.
  ///
  /// In de, this message translates to:
  /// **'Die APK ist kein neueres Update für diese App.'**
  String get errorNotNewer;

  /// No description provided for @errorActivityClosed.
  ///
  /// In de, this message translates to:
  /// **'Öffne DPVControl erneut, um das Update zu installieren.'**
  String get errorActivityClosed;

  /// No description provided for @errorActivityUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Android konnte die Seite oder den Dialog nicht öffnen.'**
  String get errorActivityUnavailable;

  /// No description provided for @errorActivityBlocked.
  ///
  /// In de, this message translates to:
  /// **'Android erlaubt das Öffnen dieser Seite oder dieses Dialogs nicht.'**
  String get errorActivityBlocked;

  /// No description provided for @errorUpdateIo.
  ///
  /// In de, this message translates to:
  /// **'Update konnte nicht geladen oder gespeichert werden. Erneut versuchen.'**
  String get errorUpdateIo;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
