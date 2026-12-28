import 'dart:convert';

import 'package:flutter/services.dart';

class AppUpdateService {
  static const _channel = MethodChannel('dpvcontrol/app_update');
  static const _repository = String.fromEnvironment(
    'APK_RELEASE_REPOSITORY',
    defaultValue: 'BubTec/DPVControl_App',
  );

  Future<String> installedVersion() async =>
      (await _channel.invokeMethod<String>('installedVersion'))!;

  Future<AppUpdate?> check(String installedVersion) async {
    final json = await _channel.invokeMethod<String>('latestRelease', {
      'repository': _repository,
    });
    return AppUpdate.fromRelease(jsonDecode(json!), installedVersion);
  }

  /// Returns false if Android opened settings to grant install permission.
  Future<bool> install(AppUpdate update) async =>
      (await _channel.invokeMethod<bool>('install', {
        'repository': _repository,
        'tag': update.tag,
        'size': update.size,
      }))!;
}

class AppUpdate {
  const AppUpdate._(this.tag, this.size);

  final String tag;
  final int size;

  String get version => tag.substring(1);

  static final _releaseTag = RegExp(r'^v(\d+)\.(\d+)\.(\d+)$');

  static AppUpdate? fromRelease(Object? release, String installedVersion) {
    if (release is! Map ||
        release['draft'] != false ||
        release['prerelease'] != false) {
      return null;
    }

    final tag = release['tag_name'];
    final candidate = tag is String ? _releaseTag.firstMatch(tag) : null;
    final installed = _releaseTag.firstMatch('v$installedVersion');
    if (tag is! String || candidate == null || installed == null) return null;

    var comparison = 0;
    for (var i = 1; i <= 3 && comparison == 0; i++) {
      comparison = BigInt.parse(
        candidate[i]!,
      ).compareTo(BigInt.parse(installed[i]!));
    }
    if (comparison <= 0) return null;

    final assets = release['assets'];
    if (assets is! List) return null;
    for (final asset in assets) {
      if (asset is Map &&
          asset['name'] == 'app-release.apk' &&
          asset['state'] == 'uploaded') {
        final size = asset['size'];
        if (size is int && size > 0) return AppUpdate._(tag, size);
      }
    }
    return null;
  }
}
