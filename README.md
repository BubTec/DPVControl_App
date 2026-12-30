# DPVControl App

[![Branch](https://img.shields.io/badge/Branch-main-blue)](https://github.com/BubTec/DPVControl_App/tree/main) [![Last commit](https://img.shields.io/github/last-commit/BubTec/DPVControl_App)](https://github.com/BubTec/DPVControl_App/commits/main) [![Issues](https://img.shields.io/github/issues/BubTec/DPVControl_App)](https://github.com/BubTec/DPVControl_App/issues) [![Pull requests](https://img.shields.io/github/issues-pr/BubTec/DPVControl_App)](https://github.com/BubTec/DPVControl_App/pulls) [![CI](https://github.com/BubTec/DPVControl_App/actions/workflows/ci.yml/badge.svg)](https://github.com/BubTec/DPVControl_App/actions/workflows/ci.yml) [![License](https://img.shields.io/github/license/BubTec/DPVControl_App)](LICENSE)

Android app (Flutter) for remote control and monitoring of the DPVControl
controller (Diver Propulsion Vehicle). The app uses the device's REST API
(`docs/api-specification.yaml`, API 1.12.0).

The app's user interface is available in German and English. The language can be
switched under **Setup**; until then the app follows the device language (German,
otherwise English). Button and menu labels in this document are the English ones.

## Screenshots

Taken on an Android 15 emulator with simulated controller data.

| Status | Remote | Data |
|:---:|:---:|:---:|
| <img src="docs/images/status.png" width="260" alt="Status screen"> | <img src="docs/images/remote.png" width="260" alt="Remote screen"> | <img src="docs/images/data.png" width="260" alt="Data screen"> |

| Sessions | Session details | Setup |
|:---:|:---:|:---:|
| <img src="docs/images/sessions.png" width="260" alt="Sessions screen"> | <img src="docs/images/session-detail.png" width="260" alt="Session details screen"> | <img src="docs/images/setup.png" width="260" alt="Setup screen"> |

## Features

- **Status**: battery, voltage/current, motor speed, temperatures, water sensors, leak/humidity warnings, device storage
- **Remote**: start/stop the motor, set speed (%), faster/slower, lamp levels, beeper, large stop button.
  With firmware 3.0.11 or newer, the motor stops after about 5 seconds when the app loses the
  connection or is in the background (e.g. phone locked)
- **Data**: live charts (voltage, state of charge, current, eRPM, duty, temperatures)
- **Sessions**: list the sessions stored on the device, view charts, share CSV files, delete all
- **Setup**: edit all device settings (values are checked against the API limits), factory reset,
  and percentage brightness sliders for the LED bar as in the web interface
- **Info**: device address, WiFi status, restart, VESC bridge mode, app and firmware updates, problem reporting (share the report and the latest session, open a prefilled GitHub issue)

## Connection

For home network operation, the device has to be connected to your home WiFi in
the *Setup* tab. Its IP address can be entered in the *Info* tab; if the device
reports it while you are connected through its own WiFi, the app remembers it
automatically. On a new connection, the app first tries the stored home network
address and otherwise falls back to the device WiFi (default SSID `DPVControl`,
address `http://4.3.2.1`). Android may ask you to confirm a WiFi change.
Automatic connection attempts only open the Android dialog if the stored WiFi
was found during the scan. If scanning is not possible, the connection can be
started manually with **Retry**. If the home network IP changes, you
may have to enter it again or pick it up through the device WiFi; the app does
not scan the network. A fixed DHCP assignment in your router avoids IP changes.

The firmware only handles one request at a time, so the app serializes all
requests.

## Updating the controller firmware

With firmware 3.0.8 or newer, the app checks for newer stable DPVControl
releases under **Info → Controller firmware**. After
confirmation, the controller downloads `firmware.bin` itself through its home
WiFi with internet access, installs the firmware and restarts. This does not
update the phone app. Earlier releases and pre-releases can be selected through
**Load other firmware versions**. Older
firmware may not be compatible with the current settings.

For older firmware or development builds without automatic updates,
**Open manual update page** opens the
controller's upload form in the browser. The phone has to be connected to the
home network or the device WiFi for this.

## Publishing Android app updates

GitHub Actions builds and tests the app when a push to `main` changes the app
code, Android files, assets or dependencies. The workflow provides
`app-release.apk` under **Artifacts** of the respective run. A test APK can also
be built manually via **Actions → Build and publish APK → Run workflow**.

On startup and when you return to it, the app checks whether a newer stable
GitHub release with `app-release.apk` is available. The check can also be
started manually under **Info → App updates**. **Update**
downloads the APK and opens the Android installer. If Android first asks you to
allow installations from this source, return to the app after granting the
permission and tap **Update** again.

1. In GitHub Actions, add the secrets `APK_KEYSTORE_BASE64` (keystore as
   Base64), `APK_KEYSTORE_PASSWORD`, `APK_KEY_ALIAS` and `APK_KEY_PASSWORD`.
   Use the same signing key for all releases. Earlier builds signed with a
   different key cannot be replaced directly by the first release; if a
   reinstallation is required, local app data is lost.
2. By default, the workflow publishes to the source repository. If that
   repository is private, set the Actions variable `APK_RELEASE_REPOSITORY` to a
   public release repository (`Owner/Repo`). Also add `APK_RELEASE_TOKEN` as an
   Actions secret with write access to **Contents** of that release repository.
   Only the release and the APK are published there.
3. A push with app changes to `main` starts the workflow. It automatically
   increases the patch version and the Android build number by the GitHub
   Actions run number, relative to the base version in `pubspec.yaml`. The
   resulting version applies to the APK and the release; the file in the
   repository stays unchanged. A rerun keeps the same run number and version.
   With signing configured, the workflow creates the release with
   `app-release.apk`. Existing releases are not overwritten. Alternatively, push
   a version tag `vMAJOR.MINOR.PATCH` or run the workflow on `main` with
   **Publish a signed release from main**. Without the signing secrets, pushes
   to `main` and version tags only produce a test APK under **Artifacts**.

### Release notes

Before publishing, the workflow runs `buildprocess/generate_release_notes.py`
(same approach as the DPVControl firmware), which summarizes the commits since
the previous version tag with an LLM and uses the result as the release text.
Configure it in GitHub Actions with the secret `LLM_API_KEY` and the variables
`LLM_BASE_URL` and `LLM_MODEL` (OpenAI-compatible or Anthropic API; the
defaults are `https://api.openai.com` and `gpt-4o-mini`). Without a key, or if
the request fails, the release text is a plain list of commit subjects.

## Development

```powershell
flutter pub get       # also regenerates lib/l10n/app_localizations*.dart
flutter analyze
flutter test
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
flutter run                   # device via USB
```

Flutter 3.50.4 or newer is recommended for development. On Windows, developer
mode has to be enabled (symlinks for plugins).

The read-only integration tests run on a connected Android device or emulator
against an explicitly specified controller or scooter emulator:

```sh
flutter test integration_test/device_read_only_test.dart \
  --dart-define=DPV_TEST_URL='http://<host>:<port>'
```

The tests read status, version, settings, data and sessions; they send no
control commands and change no device settings. Without `DPV_TEST_URL` they are
skipped. Flutter installs a test build of the app for this and uninstalls it
after the test by default, so use a test device or an emulator and back up local
app data first if necessary.

## Project structure

```
lib/api/      HTTP client (serialized, timeouts, error messages)
lib/l10n/     German and English texts (`app_de.arb`, `app_en.arb`), language choice
lib/models/   status, data points, sessions, settings (JSON map, unknown fields are preserved)
lib/state/    DeviceController (connection, polling, commands)
lib/screens/  Status, Remote, Data, Sessions, Setup, Info
android/      Kotlin: WiFi binding (MethodChannel), cleartext HTTP allowed
```
