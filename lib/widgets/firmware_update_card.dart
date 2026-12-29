import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/dpv_client.dart';
import '../api/firmware_update_service.dart';
import '../state/device_controller.dart';
import 'common.dart';

class FirmwareUpdateCard extends StatefulWidget {
  const FirmwareUpdateCard({super.key});

  @override
  State<FirmwareUpdateCard> createState() => _FirmwareUpdateCardState();
}

class _FirmwareUpdateCardState extends State<FirmwareUpdateCard> {
  final _service = FirmwareUpdateService();
  ({String baseUrl, String version, String tag})? _available;
  bool _checking = false;
  List<({String tag, bool prerelease})> _releases = [];
  String? _selectedTag;
  String? _releasesBaseUrl;
  String? _releasesVersion;

  Future<void> _loadReleases(DeviceController device, String version) async {
    final baseUrl = device.baseUrl;
    setState(() {
      _checking = true;
      _releases = [];
      _selectedTag = null;
    });
    try {
      final releases = await _service.recentReleases();
      if (!mounted ||
          !device.isConnected ||
          device.baseUrl != baseUrl ||
          device.version?.version != version) {
        return;
      }
      setState(() {
        _releases = releases;
        _releasesBaseUrl = baseUrl;
        _releasesVersion = version;
      });
      if (releases.isEmpty) {
        showSnack(context, 'Keine unterstützten Releases gefunden.');
      }
    } on PlatformException catch (error) {
      if (mounted) {
        reportResult(
          context,
          error.message ?? 'Firmware-Suche fehlgeschlagen.',
        );
      }
    } on FormatException {
      if (mounted) {
        reportResult(context, 'GitHub hat ungültige Release-Daten geliefert.');
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _check(DeviceController device, String version) async {
    final baseUrl = device.baseUrl;
    setState(() {
      _checking = true;
      _available = null;
    });
    try {
      final tag = await _service.check(version);
      if (!mounted ||
          !device.isConnected ||
          device.baseUrl != baseUrl ||
          device.version?.version != version) {
        return;
      }
      if (tag == null) {
        showSnack(context, 'Keine neuere offizielle Firmware verfügbar.');
      } else {
        setState(
          () => _available = (baseUrl: baseUrl, version: version, tag: tag),
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        reportResult(
          context,
          error.message ?? 'Firmware-Suche fehlgeschlagen.',
        );
      }
    } on FormatException {
      if (mounted) {
        reportResult(context, 'GitHub hat ungültige Release-Daten geliefert.');
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _install(
    DeviceController device,
    ({String baseUrl, String version, String tag}) update,
  ) async {
    final confirmed = await confirm(
      context,
      title: 'Firmware ${update.tag} installieren?',
      message:
          'Der Controller lädt die Firmware über sein Heim-WLAN und '
          'startet neu. Ältere Versionen sind möglicherweise nicht mit den aktuellen '
          'Einstellungen kompatibel. Motor gestoppt und Controller eingeschaltet lassen.',
      action: 'Installieren',
    );
    if (!confirmed || !mounted) return;
    try {
      await device.updateFirmware(
        FirmwareUpdateService.downloadUrl(update.tag),
        expectedBaseUrl: update.baseUrl,
        expectedVersion: update.version,
      );
      if (mounted) {
        setState(() => _available = null);
        showSnack(context, 'Firmware installiert. Der Controller startet neu.');
      }
    } on DpvApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 404 || error.statusCode == 405) {
        setState(() => _available = null);
        reportResult(
          context,
          'Diese Firmware unterstützt kein automatisches '
          'Update. Öffne die manuelle Update-Seite.',
        );
      } else if (error.statusCode == null) {
        setState(() => _available = null);
        reportResult(
          context,
          'Keine Antwort vom Controller (${error.message}). '
          'Er startet eventuell neu; die installierte Version wird nach '
          'dem Verbinden erneut geprüft.',
        );
      } else {
        reportResult(context, error.message);
      }
    }
  }

  Future<void> _openManualUpdate(String baseUrl) async {
    try {
      await _service.openManualUpdate(baseUrl);
    } on PlatformException catch (error) {
      if (mounted) {
        reportResult(
          context,
          error.message ?? 'Update-Seite konnte nicht geöffnet werden.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final device = context.watch<DeviceController>();
    final version = device.version?.version;
    final supported =
        version != null &&
        FirmwareUpdateService.supportsAutomaticUpdate(version);
    final update = _available;
    final available =
        update != null &&
        update.baseUrl == device.baseUrl &&
        update.version == version;
    return SectionCard(
      title: 'Controller-Firmware',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValueTile(label: 'Installiert', value: version ?? '–'),
          if (device.isUpdatingFirmware) ...[
            const LinearProgressIndicator(),
            const Text('Firmware wird geladen und installiert …'),
          ] else ...[
            if (supported) ...[
              OutlinedButton(
                onPressed: device.isConnected && !_checking
                    ? () => _check(device, version)
                    : null,
                child: Text(
                  _checking ? 'Suche läuft …' : 'Nach Firmware suchen',
                ),
              ),
              if (available)
                FilledButton(
                  onPressed:
                      device.isConnected && !device.status.motorOn && !_checking
                      ? () => _install(device, update)
                      : null,
                  child: Text('Firmware ${update.tag} installieren'),
                ),
              if (available && device.status.motorOn)
                const Text('Motor zuerst stoppen.'),
              OutlinedButton(
                onPressed: device.isConnected && !_checking
                    ? () => _loadReleases(device, version)
                    : null,
                child: const Text('Andere Firmware-Versionen laden'),
              ),
              if (_releases.isNotEmpty &&
                  _releasesBaseUrl == device.baseUrl &&
                  _releasesVersion == version) ...[
                DropdownButtonFormField<String>(
                  initialValue: _selectedTag,
                  decoration: const InputDecoration(
                    labelText: 'Firmware-Version',
                  ),
                  items: [
                    for (final release in _releases)
                      DropdownMenuItem(
                        value: release.tag,
                        child: Text(
                          '${release.tag}${release.prerelease ? ' (Vorabversion)' : ''}',
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _selectedTag = value),
                ),
                FilledButton(
                  onPressed:
                      device.isConnected &&
                          !device.status.motorOn &&
                          !_checking &&
                          _selectedTag != null
                      ? () => _install(device, (
                          baseUrl: device.baseUrl,
                          version: version,
                          tag: _selectedTag!,
                        ))
                      : null,
                  child: const Text('Ausgewählte Firmware installieren'),
                ),
                if (device.status.motorOn) const Text('Motor zuerst stoppen.'),
              ],
            ] else if (device.isConnected && version != null)
              const Text(
                'Für diese Version die manuelle Update-Seite verwenden.',
              ),
            OutlinedButton.icon(
              onPressed: device.isConnected
                  ? () => _openManualUpdate(device.baseUrl)
                  : null,
              icon: const Icon(Icons.open_in_browser),
              label: const Text('Manuelle Update-Seite öffnen'),
            ),
          ],
        ],
      ),
    );
  }
}
