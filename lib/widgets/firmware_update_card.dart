import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/dpv_client.dart';
import '../api/firmware_update_service.dart';
import '../state/device_controller.dart';
import 'common.dart';
import '../l10n/l10n.dart';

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
        showSnack(context, context.l10n.noSupportedReleases);
      }
    } on PlatformException catch (error) {
      if (mounted) {
        reportResult(
          context,
          platformErrorText(
            context.l10n,
            error,
            context.l10n.firmwareCheckFailed,
          ),
        );
      }
    } on FormatException {
      if (mounted) {
        reportResult(context, context.l10n.invalidReleaseData);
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
        showSnack(context, context.l10n.noNewerFirmware);
      } else {
        setState(
          () => _available = (baseUrl: baseUrl, version: version, tag: tag),
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        reportResult(
          context,
          platformErrorText(
            context.l10n,
            error,
            context.l10n.firmwareCheckFailed,
          ),
        );
      }
    } on FormatException {
      if (mounted) {
        reportResult(context, context.l10n.invalidReleaseData);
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
      title: context.l10n.installFirmwareTitle(update.tag),
      message: context.l10n.installFirmwareMessage,
      action: context.l10n.install,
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
        showSnack(context, context.l10n.firmwareInstalled);
      }
    } on DpvApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 404 || error.statusCode == 405) {
        setState(() => _available = null);
        reportResult(
          context,
          context.l10n.noAutoUpdate,
        );
      } else if (error.statusCode == null) {
        setState(() => _available = null);
        reportResult(
          context,
          context.l10n.noControllerReply(error.message),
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
          platformErrorText(
            context.l10n,
            error,
            context.l10n.manualPageFailed,
          ),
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
      title: context.l10n.controllerFirmware,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValueTile(label: context.l10n.installed, value: version ?? '–'),
          if (device.isUpdatingFirmware) ...[
            const LinearProgressIndicator(),
            Text(context.l10n.firmwareInstalling),
          ] else ...[
            if (supported) ...[
              OutlinedButton(
                onPressed: device.isConnected && !_checking
                    ? () => _check(device, version)
                    : null,
                child: Text(
                  _checking
                      ? context.l10n.searching
                      : context.l10n.checkFirmware,
                ),
              ),
              if (available)
                FilledButton(
                  onPressed:
                      device.isConnected && !device.status.motorOn && !_checking
                      ? () => _install(device, update)
                      : null,
                  child: Text(context.l10n.installFirmwareTag(update.tag)),
                ),
              if (available && device.status.motorOn)
                Text(context.l10n.stopMotorFirst),
              OutlinedButton(
                onPressed: device.isConnected && !_checking
                    ? () => _loadReleases(device, version)
                    : null,
                child: Text(context.l10n.loadOtherFirmware),
              ),
              if (_releases.isNotEmpty &&
                  _releasesBaseUrl == device.baseUrl &&
                  _releasesVersion == version) ...[
                DropdownButtonFormField<String>(
                  initialValue: _selectedTag,
                  decoration: InputDecoration(
                    labelText: context.l10n.firmwareVersion,
                  ),
                  items: [
                    for (final release in _releases)
                      DropdownMenuItem(
                        value: release.tag,
                        child: Text(
                          '${release.tag}${release.prerelease ? ' (${context.l10n.prerelease})' : ''}',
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
                  child: Text(context.l10n.installSelectedFirmware),
                ),
                if (device.status.motorOn) Text(context.l10n.stopMotorFirst),
              ],
            ] else if (device.isConnected && version != null)
              Text(context.l10n.useManualPage),
            OutlinedButton.icon(
              onPressed: device.isConnected
                  ? () => _openManualUpdate(device.baseUrl)
                  : null,
              icon: const Icon(Icons.open_in_browser),
              label: Text(context.l10n.openManualPage),
            ),
          ],
        ],
      ),
    );
  }
}
