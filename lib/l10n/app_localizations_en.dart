// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get titleRemote => 'Remote control';

  @override
  String get titleData => 'Data';

  @override
  String get titleSettings => 'Settings';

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
  String get cancel => 'Cancel';

  @override
  String get reset => 'Reset';

  @override
  String get start => 'Start';

  @override
  String get delete => 'Delete';

  @override
  String get refresh => 'Refresh';

  @override
  String get update => 'Update';

  @override
  String get reload => 'Reload';

  @override
  String get retry => 'Retry';

  @override
  String get later => 'Later';

  @override
  String get saveAndConnect => 'Save and connect';

  @override
  String connectingWifi(Object ssid) {
    return 'Connecting to WiFi $ssid – confirm in the system dialog if asked …';
  }

  @override
  String connectingTo(Object url) {
    return 'Connecting to $url …';
  }

  @override
  String notConnectedTo(Object url) {
    return 'Not connected to $url. Connect to the DPV WiFi (default: DPVControl).';
  }

  @override
  String get noNewerAppVersion => 'No newer app version with an APK available.';

  @override
  String get updateCheckFailed => 'Update check failed.';

  @override
  String get invalidReleaseData => 'GitHub returned invalid release data.';

  @override
  String get allowInstall =>
      'Allow installation for DPVControl. Then return to the app and tap “Update” again.';

  @override
  String get updateDownloadFailed => 'The update could not be downloaded.';

  @override
  String get appUpdates => 'App updates';

  @override
  String get appVersion => 'App version';

  @override
  String get checkingUpdates => 'Checking for updates …';

  @override
  String get checkUpdates => 'Check for updates';

  @override
  String updateLoading(Object version) {
    return 'Downloading DPVControl $version …';
  }

  @override
  String updateAvailable(Object version) {
    return 'DPVControl $version is available.';
  }

  @override
  String get leakTitle => 'Water leak!';

  @override
  String get leakFront => 'Front sensor reports water';

  @override
  String get leakBack => 'Rear sensor reports water';

  @override
  String get alarmStoredFront => 'Stored alarm: front';

  @override
  String get alarmStoredBack => 'Stored alarm: rear';

  @override
  String get alarmStored => 'Stored alarm';

  @override
  String get resetAlarmTitle => 'Reset alarm?';

  @override
  String get resetAlarmMessage =>
      'Only reset after the housing has been checked and is dry.';

  @override
  String get leakAlarmResetDone => 'Leak alarm reset';

  @override
  String get resetLeakAlarm => 'Reset leak alarm';

  @override
  String get highHumidity => 'High humidity';

  @override
  String get highHumidityText =>
      'Humidity in the housing is above the warning level. Check the housing.';

  @override
  String get loggingPaused => 'Logging paused';

  @override
  String get loggingPausedText =>
      'Device storage is full or unavailable. Delete old sessions.';

  @override
  String get battery => 'Battery';

  @override
  String get voltage => 'Voltage';

  @override
  String get inputCurrent => 'Input current';

  @override
  String get drive => 'Drive';

  @override
  String get running => 'running';

  @override
  String get off => 'off';

  @override
  String get on => 'on';

  @override
  String get speed => 'Motor speed';

  @override
  String get dutyCycle => 'Duty cycle';

  @override
  String get motorCurrent => 'Motor current';

  @override
  String get motorTemperature => 'Motor temperature';

  @override
  String get mosfetTemperature => 'MOSFET temperature';

  @override
  String get device => 'Device';

  @override
  String get lamp => 'Lamp';

  @override
  String lampLevelOf(Object level, Object max) {
    return 'Level $level / $max';
  }

  @override
  String get beeper => 'Beeper';

  @override
  String get waterSensors => 'Water sensor front / rear';

  @override
  String get wet => 'WET';

  @override
  String get dry => 'dry';

  @override
  String get environment => 'Ambient';

  @override
  String get totalUptime => 'Total operating time';

  @override
  String get deviceStorage => 'Device storage';

  @override
  String storageUsed(Object used, Object total) {
    return '$used of $total used';
  }

  @override
  String get motorStop => 'STOP MOTOR';

  @override
  String get motor => 'Motor';

  @override
  String get slower => 'Slower';

  @override
  String get faster => 'Faster';

  @override
  String setSpeed(Object percent) {
    return 'Set speed ($percent %)';
  }

  @override
  String startMotorPercent(Object percent) {
    return 'Start motor ($percent %)';
  }

  @override
  String get startMotorTitle => 'Start motor?';

  @override
  String startMotorMessage(Object percent) {
    return 'The drive starts at $percent %. Make sure the propeller is clear.';
  }

  @override
  String get lampOff => 'Off';

  @override
  String lampLevel(Object level) {
    return 'Level $level';
  }

  @override
  String get beeping => 'beeping now';

  @override
  String get beeperSubtitle => 'Device signal tones';

  @override
  String livePoints(Object count) {
    return '$count data points (live, about 1 per second)';
  }

  @override
  String get noConnectionLast => 'No connection – last readings';

  @override
  String get notEnoughData => 'Not enough data for charts yet.';

  @override
  String get stateOfCharge => 'State of charge';

  @override
  String get current => 'Current';

  @override
  String get input => 'Input';

  @override
  String get temperatures => 'Temperatures';

  @override
  String get noData => 'No data';

  @override
  String get deleteAllTitle => 'Delete all sessions?';

  @override
  String get deleteAllMessage =>
      'All recorded sessions on the device will be permanently deleted.';

  @override
  String sessionsDeleted(Object count) {
    return '$count sessions deleted';
  }

  @override
  String get connectToLoadSessions => 'Connect to load sessions.';

  @override
  String get noSessions => 'No sessions on the device.';

  @override
  String get deleteAll => 'Delete all';

  @override
  String parts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String dataPointsParts(Object count, Object parts) {
    return '$count data points · $parts';
  }

  @override
  String get truncated => 'truncated';

  @override
  String exportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get shareCsv => 'Share CSV';

  @override
  String get summary => 'Summary';

  @override
  String get duration => 'Duration';

  @override
  String get pointsTotalChart => 'Data points (total / in chart)';

  @override
  String get batteryStartEnd => 'Battery start → end';

  @override
  String get maxInputCurrent => 'Max. input current (in chart)';

  @override
  String get maxMotorTemperature => 'Max. motor temperature (in chart)';

  @override
  String get rebootTitle => 'Restart device?';

  @override
  String get rebootMessage =>
      'The ESP32 restarts and is unreachable for about 30 seconds. The motor is stopped.';

  @override
  String get restart => 'Restart';

  @override
  String get rebootDone => 'Restart triggered';

  @override
  String get bridgeTitle => 'Start VESC bridge?';

  @override
  String get bridgeMessage =>
      'The device restarts in bridge mode (WiFi + VESC pass-through only, TCP port 65102). Motor control, buttons and logging are then inactive. Power cycling returns to the normal firmware.';

  @override
  String bridgeStarting(Object address) {
    return 'VESC bridge starting: $address';
  }

  @override
  String get motorRunningStopFirst => 'Motor is running – stop it first.';

  @override
  String get connection => 'Connection';

  @override
  String get homeAddressLabel => 'Home network IP or device address';

  @override
  String get homeAddressHelper =>
      'Leave empty if only the device WiFi is used.';

  @override
  String savedHome(Object url) {
    return 'Saved home network: $url';
  }

  @override
  String get notConfigured => 'not set up';

  @override
  String get homePreferred =>
      'The home network is preferred; otherwise the device WiFi is used. The home network IP is also taken from the device status.';

  @override
  String get deviceWifi => 'Device WiFi';

  @override
  String get savedWifi => 'Saved WiFi';

  @override
  String get autoJoin => 'Connect to WiFi automatically';

  @override
  String get autoJoinText => 'The app connects to the saved WiFi by itself.';

  @override
  String get changeWifi => 'Change WiFi / password';

  @override
  String get setupWifi => 'Set up WiFi';

  @override
  String get connectedWith => 'Connected to';

  @override
  String get uptime => 'Uptime';

  @override
  String get wifiMode => 'WiFi mode';

  @override
  String get accessPoint => 'Access point';

  @override
  String get homeNetwork => 'Home network';

  @override
  String get maintenance => 'Maintenance';

  @override
  String get startBridge => 'Start VESC bridge';

  @override
  String get rebootDevice => 'Restart device';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String shareFailed(Object error) {
    return 'Sharing failed: $error';
  }

  @override
  String get reportCopied =>
      'Report copied to the clipboard. Paste it into the form.';

  @override
  String get browserFailed => 'The browser could not be opened.';

  @override
  String get howTo => 'How it works';

  @override
  String get howToText =>
      '1. \"Share files\" creates the report and the latest session. This also works without internet, for example in the device WiFi.\n2. \"Open GitHub form\" copies the report to the clipboard and opens the issue in the browser. You need internet and a GitHub account for this.\n3. Paste the report into the \"Device and app information\" field, upload the shared files and describe the problem.';

  @override
  String get preview => 'Preview';

  @override
  String get session => 'Session';

  @override
  String willBeSent(Object name) {
    return 'Will be included: $name';
  }

  @override
  String get noSessionToSend =>
      'No session available or the device is not connected.';

  @override
  String get shareFiles => 'Share files';

  @override
  String get openGithubForm => 'Open GitHub form';

  @override
  String get noSupportedReleases => 'No supported releases found.';

  @override
  String get firmwareCheckFailed => 'Firmware check failed.';

  @override
  String get noNewerFirmware => 'No newer official firmware available.';

  @override
  String installFirmwareTitle(Object tag) {
    return 'Install firmware $tag?';
  }

  @override
  String get installFirmwareMessage =>
      'The controller downloads the firmware through its home WiFi and restarts. Older versions may not be compatible with the current settings. Keep the motor stopped and the controller powered on.';

  @override
  String get install => 'Install';

  @override
  String get firmwareInstalled =>
      'Firmware installed. The controller is restarting.';

  @override
  String get noAutoUpdate =>
      'This firmware does not support automatic updates. Open the manual update page.';

  @override
  String noControllerReply(Object error) {
    return 'No reply from the controller ($error). It may be restarting; the installed version is checked again after reconnecting.';
  }

  @override
  String get manualPageFailed => 'The update page could not be opened.';

  @override
  String get controllerFirmware => 'Controller firmware';

  @override
  String get installed => 'Installed';

  @override
  String get firmwareInstalling => 'Downloading and installing firmware …';

  @override
  String get searching => 'Searching …';

  @override
  String get checkFirmware => 'Check for firmware';

  @override
  String installFirmwareTag(Object tag) {
    return 'Install firmware $tag';
  }

  @override
  String get stopMotorFirst => 'Stop the motor first.';

  @override
  String get loadOtherFirmware => 'Load other firmware versions';

  @override
  String get firmwareVersion => 'Firmware version';

  @override
  String get prerelease => 'pre-release';

  @override
  String get installSelectedFirmware => 'Install selected firmware';

  @override
  String get useManualPage => 'Use the manual update page for this version.';

  @override
  String get openManualPage => 'Open manual update page';

  @override
  String get passwordRequired => 'Password required – this WiFi is encrypted';

  @override
  String get passwordTooShort => 'WPA2 passwords have at least 8 characters';

  @override
  String get wifiDialogTitle => 'Set up the DPV WiFi';

  @override
  String get wifiDialogText =>
      'Select your DPV\'s WiFi and enter the password. The app remembers it and connects by itself from then on.';

  @override
  String get foundNetworks => 'Networks found';

  @override
  String get scanAgain => 'Scan again';

  @override
  String get scanNotPossible =>
      'Scanning not possible (location permission?). Please enter the name below.';

  @override
  String get noNetworks => 'No networks found. Please enter the name below.';

  @override
  String get wifiName => 'WiFi name (SSID)';

  @override
  String get password => 'Password';

  @override
  String get passwordOpen => 'Password (open WiFi, leave empty)';

  @override
  String get groupBlocking => 'Jam detection';

  @override
  String get groupLedBar => 'LED bar';

  @override
  String get groupDeviceAp => 'Device WiFi (access point)';

  @override
  String get groupStation => 'Home network (station)';

  @override
  String get groupSystem => 'System';

  @override
  String get speedSteps => 'Speed steps';

  @override
  String get minSpeed => 'Minimum speed (fraction)';

  @override
  String get maxRpm => 'Maximum motor speed';

  @override
  String get maxBatteryCurrent => 'Max. battery current';

  @override
  String get speedUpTime => 'Speed-up time';

  @override
  String get speedDownTime => 'Slow-down time';

  @override
  String get maxOverload => 'Max. overload time';

  @override
  String get standbyAfter => 'Standby after';

  @override
  String get jamMin => 'Jam minimum';

  @override
  String get jamThreshold => 'Jam threshold';

  @override
  String get cellsInSeries => 'Cells in series';

  @override
  String get ledCount => 'Number of LEDs';

  @override
  String get brightness => 'Brightness';

  @override
  String get brightnessSecond => 'Brightness (second level)';

  @override
  String get pwmFrequency => 'PWM frequency';

  @override
  String get staSsid => 'SSID (empty = off)';

  @override
  String get apAutoOff => 'WiFi auto-off after (0 = never)';

  @override
  String get apKeepOn => 'Keep access point on with home network';

  @override
  String get logLevel => 'Log level (0 error, 1 info, 2 debug)';

  @override
  String get blinkStart => 'Standby blink starts after';

  @override
  String get blinkDuration => 'Standby blink duration';

  @override
  String get humidityWarn => 'Humidity warning from (0 = off, else 50–95)';

  @override
  String get humidityDelay => 'Humidity warning delay';

  @override
  String get beeperEnabled => 'Beeper enabled';

  @override
  String get savedRestart =>
      'Saved. WiFi changes apply after the device restarts.';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get factoryTitle => 'Factory settings?';

  @override
  String get factoryMessage => 'All device settings will be reset.';

  @override
  String get factoryDone => 'Factory settings restored';

  @override
  String get integerRequired => 'Whole number required';

  @override
  String get humidityRange => '0 (off) or 50 – 95';

  @override
  String atLeast(Object value) {
    return 'At least $value';
  }

  @override
  String atMost(Object value) {
    return 'At most $value';
  }

  @override
  String get numberRequired => 'Number required';

  @override
  String maxChars(Object count) {
    return 'At most $count characters';
  }

  @override
  String get loadSettings => 'Load settings';

  @override
  String get connectToEdit => 'Connect to edit device settings.';

  @override
  String get saveToDevice => 'Save to device';

  @override
  String get reloadFromDevice => 'Reload from device';

  @override
  String get factorySettings => 'Factory settings';

  @override
  String get ledBarZeroNote =>
      'At 0 %, the visual leak and humidity warnings are off.';

  @override
  String sliderOutOfRange(Object value) {
    return 'The current value $value is above the slider range and is kept until the slider is moved.';
  }

  @override
  String lampLevels(Object count) {
    return 'Levels including “Off”: $count';
  }

  @override
  String lampBrightness(Object level) {
    return 'Brightness level $level';
  }

  @override
  String get scanUnavailable =>
      'WiFi scan not possible. Start the connection manually if needed.';

  @override
  String wifiNotFound(Object ssid) {
    return 'WiFi $ssid not found. Start the connection manually if needed.';
  }

  @override
  String wifiJoinFailed(Object ssid) {
    return 'Could not connect to WiFi $ssid';
  }

  @override
  String wifiJoinHint(Object ssid) {
    return 'Connection to \"$ssid\" failed. Check name and password.';
  }

  @override
  String get firmwareUpdateRunning => 'Firmware update in progress.';

  @override
  String get connectionChanged => 'The device connection has changed.';

  @override
  String get addressChanged => 'The device address has changed.';

  @override
  String timeout(Object host) {
    return 'Timeout: $host is not responding';
  }

  @override
  String noConnectionTo(Object host, Object error) {
    return 'No connection to $host ($error)';
  }

  @override
  String connectionError(Object error) {
    return 'Connection error: $error';
  }

  @override
  String get invalidReply => 'Invalid response from device';

  @override
  String get actionFailed => 'Action failed';

  @override
  String get notDpvDevice => 'Not a DPVControl device';

  @override
  String sessionUnavailable(Object status) {
    return 'Session not available (HTTP $status)';
  }

  @override
  String get noDataRecorded => 'No data recorded yet.';

  @override
  String get updateNotConfirmed => 'The device did not confirm the update.';

  @override
  String get errorFirmwarePage =>
      'The address of the firmware update page is invalid.';

  @override
  String get errorRepository =>
      'The GitHub repository for app updates is invalid.';

  @override
  String get errorNoInternet => 'App updates require an internet connection.';

  @override
  String get errorNoRelease => 'No public app release found on GitHub.';

  @override
  String errorReleaseHttp(Object status) {
    return 'GitHub update check failed (HTTP $status).';
  }

  @override
  String get errorInvalidApk =>
      'The GitHub release does not contain a valid update APK.';

  @override
  String get errorRedirect =>
      'The APK was redirected to an unexpected address.';

  @override
  String get errorIncomplete => 'The APK download is incomplete or invalid.';

  @override
  String get errorLocation => 'GitHub returned an invalid download address.';

  @override
  String errorDownloadHttp(Object status) {
    return 'APK download failed (HTTP $status).';
  }

  @override
  String get errorTooManyRedirects =>
      'GitHub redirected the APK download too often.';

  @override
  String get errorNotNewer => 'The APK is not a newer update for this app.';

  @override
  String get errorActivityClosed =>
      'Open DPVControl again to install the update.';

  @override
  String get errorActivityUnavailable =>
      'Android could not open the page or dialog.';

  @override
  String get errorActivityBlocked =>
      'Android does not allow opening this page or dialog.';

  @override
  String get errorUpdateIo =>
      'The update could not be downloaded or saved. Try again.';
}
