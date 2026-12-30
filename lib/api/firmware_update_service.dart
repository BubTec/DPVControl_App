import 'dart:convert';

import 'package:flutter/services.dart';

class FirmwareUpdateService {
  static const _channel = MethodChannel('dpvcontrol/app_update');
  static const _repository = 'BubTec/DPVControl';

  /// Older releases either lack the endpoint or cannot reliably follow
  /// GitHub's signed download redirect.
  static bool supportsAutomaticUpdate(String version) {
    final parts = _versionParts(version);
    return parts != null && _compare(parts, const [3, 0, 8]) >= 0;
  }

  /// Older firmware keeps a remotely driven motor running without keepalive.
  /// Before 3.0.1 it would even take the keepalive for a stop command.
  static bool needsMotorKeepAlive(String version) {
    final parts = _versionParts(version);
    return parts == null || _compare(parts, const [3, 0, 11]) >= 0;
  }

  Future<String?> check(String installedVersion) async {
    final json = await _channel.invokeMethod<String>('latestRelease', {
      'repository': _repository,
    });
    if (json == null) throw const FormatException('Missing release metadata');
    return newerReleaseTag(jsonDecode(json), installedVersion);
  }

  Future<List<({String tag, bool prerelease})>> recentReleases() async {
    final json = await _channel.invokeMethod<String>('recentReleases', {
      'repository': _repository,
    });
    if (json == null) throw const FormatException('Missing release metadata');
    final releases = jsonDecode(json);
    if (releases is! List) throw const FormatException('Invalid release list');
    return [
      for (final release in releases)
        if (_isSupportedRelease(release))
          (
            tag: release['tag_name'] as String,
            prerelease: release['prerelease'] == true,
          ),
    ];
  }

  static bool _isSupportedRelease(Object? release) {
    if (release is! Map || release['draft'] != false) return false;
    final tag = release['tag_name'];
    if (tag is! String || !tag.startsWith('v')) return false;
    final version = _versionParts(tag.substring(1));
    if (version == null || _compare(version, const [3, 0, 5]) < 0) return false;
    final assets = release['assets'];
    if (assets is! List) return false;
    return assets.any(
      (asset) =>
          asset is Map &&
          asset['name'] == 'firmware.bin' &&
          asset['state'] == 'uploaded' &&
          asset['browser_download_url'] == downloadUrl(tag),
    );
  }

  Future<void> openManualUpdate(String baseUrl) async {
    await _channel.invokeMethod<bool>('openFirmwarePage', {
      'url': Uri.parse(baseUrl).resolve('/update').toString(),
    });
  }

  static String? newerReleaseTag(Object? release, String installedVersion) {
    if (release is! Map ||
        release['draft'] != false ||
        release['prerelease'] != false) {
      return null;
    }
    final tag = release['tag_name'];
    if (tag is! String || !tag.startsWith('v')) return null;
    final current = _versionParts(installedVersion);
    final latest = _versionParts(tag.substring(1));
    if (current == null || latest == null || _compare(latest, current) <= 0) {
      return null;
    }
    final assets = release['assets'];
    if (assets is! List) return null;
    final url = downloadUrl(tag);
    return assets.any(
          (asset) =>
              asset is Map &&
              asset['name'] == 'firmware.bin' &&
              asset['state'] == 'uploaded' &&
              asset['browser_download_url'] == url,
        )
        ? tag
        : null;
  }

  static String downloadUrl(String tag) {
    if (!tag.startsWith('v') || _versionParts(tag.substring(1)) == null) {
      throw const FormatException('Invalid firmware release tag');
    }
    return 'https://github.com/$_repository/releases/download/$tag/firmware.bin';
  }

  static final _version = RegExp(r'^(\d+)\.(\d+)\.(\d+)$');

  static List<int>? _versionParts(String version) {
    final match = _version.firstMatch(version);
    if (match == null || match.end != version.length) return null;
    final parts = [
      for (var index = 1; index <= 3; index++) int.tryParse(match[index]!),
    ];
    if (parts.any((part) => part == null)) return null;
    return parts.cast<int>();
  }

  static int _compare(List<int> first, List<int> second) {
    for (var index = 0; index < 3; index++) {
      final difference = first[index].compareTo(second[index]);
      if (difference != 0) return difference;
    }
    return 0;
  }
}
