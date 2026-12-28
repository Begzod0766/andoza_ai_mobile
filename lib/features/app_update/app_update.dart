import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/auth_provider.dart';

/// "Update available" flow (spec
/// docs/superpowers/specs/2026-12-17-app-update-prompt-design.md).
///
/// - Forced: installed < the server's `min_version` → a blocking screen.
/// - iPhone soft: a newer App Store version → a dialog, once per version.
/// - Android soft: Google Play flexible update, once per version code.
/// Any failed check (offline, server error, not a Play install) is silent.

enum UpdatePlatform { ios, android }

/// iPhone: the version the soft dialog was last shown for.
const promptedVersionKey = 'app_update.prompted_version';

/// Android: the Play version code a flexible update was last started for.
const promptedCodeKey = 'app_update.prompted_code';

const appStoreId = '6833439406';
const iosBundleId = 'uz.andozaai.app';
const androidPackage = 'andozaai.com';

/// How long a check may take before it is given up (silently).
const updateCheckTimeout = Duration(seconds: 6);

// ---------------------------------------------------------------------------
// Versions
// ---------------------------------------------------------------------------

/// `1.0.10+44` → `[1, 0, 10]`; null when not `digits(.digits)*`.
List<int>? parseVersion(String? version) {
  if (version == null) return null;
  final core = version.trim().split('+').first;
  if (!RegExp(r'^\d+(\.\d+)*$').hasMatch(core)) return null;
  return core.split('.').map(int.parse).toList();
}

/// Numeric comparison, missing parts are 0, build numbers ignored.
/// Unreadable versions compare equal.
int compareVersions(String a, String b) {
  final x = parseVersion(a), y = parseVersion(b);
  if (x == null || y == null) return 0;
  final n = x.length > y.length ? x.length : y.length;
  for (var i = 0; i < n; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d;
  }
  return 0;
}

/// True only when both versions are readable and [installed] < [other].
bool isOlderThan(String? installed, String? other) {
  if (parseVersion(installed) == null || parseVersion(other) == null) {
    return false;
  }
  return compareVersions(installed!, other!) < 0;
}

/// The version to offer in the iPhone dialog, or null: newer than
/// [installed] and newer than the one offered last time.
String? softPromptVersion({
  required String installed,
  required String? latest,
  String? alreadyPrompted,
}) {
  if (!isOlderThan(installed, latest)) return null;
  if (alreadyPrompted != null &&
      parseVersion(alreadyPrompted) != null &&
      compareVersions(latest!, alreadyPrompted) <= 0) {
    return null;
  }
  return latest;
}

// ---------------------------------------------------------------------------
// Server policy (GET /app/version)
// ---------------------------------------------------------------------------

class UpdatePolicy {
  const UpdatePolicy({this.minVersion, this.latestVersion});

  factory UpdatePolicy.fromJson(
    Map<String, dynamic> json,
    UpdatePlatform platform,
  ) {
    final part = json[platform.name];
    if (part is! Map) return const UpdatePolicy();
    String? read(String key) {
      final v = part[key];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    return UpdatePolicy(
      minVersion: read('min_version'),
      latestVersion: read('latest_version'),
    );
  }

  final String? minVersion;
  final String? latestVersion;
}

// ---------------------------------------------------------------------------
// Google Play in-app updates
// ---------------------------------------------------------------------------

class PlayUpdateInfo {
  const PlayUpdateInfo({
    this.available = false,
    this.flexibleAllowed = false,
    this.immediateAllowed = false,
    this.versionCode,
    this.downloaded = false,
  });

  final bool available;
  final bool flexibleAllowed;
  final bool immediateAllowed;
  final int? versionCode;

  /// A flexible update finished downloading and waits to be installed.
  final bool downloaded;
}

/// Start a flexible update only once per Play version code.
bool shouldStartFlexible(PlayUpdateInfo info, {required int? promptedCode}) {
  if (!info.available || !info.flexibleAllowed) return false;
  if (info.versionCode != null && info.versionCode == promptedCode) {
    return false;
  }
  return true;
}

abstract class PlayUpdater {
  /// Throws when Play cannot answer (e.g. the app was not installed from Play).
  Future<PlayUpdateInfo> check();

  /// Play's full-screen update. False when declined or failed.
  Future<bool> performImmediate();

  /// Play's consent sheet, then a background download. True once the
  /// download finished; false when declined or failed.
  Future<bool> startFlexible();

  /// Installs a downloaded flexible update; the app restarts.
  Future<void> completeFlexible();
}

class InAppPlayUpdater implements PlayUpdater {
  const InAppPlayUpdater();

  @override
  Future<PlayUpdateInfo> check() async {
    final info = await InAppUpdate.checkForUpdate();
    return PlayUpdateInfo(
      available: info.updateAvailability == UpdateAvailability.updateAvailable,
      flexibleAllowed: info.flexibleUpdateAllowed,
      immediateAllowed: info.immediateUpdateAllowed,
      versionCode: info.availableVersionCode,
      downloaded: info.installStatus == InstallStatus.downloaded,
    );
  }

  @override
  Future<bool> performImmediate() async =>
      await InAppUpdate.performImmediateUpdate() == AppUpdateResult.success;

  @override
  Future<bool> startFlexible() async =>
      await InAppUpdate.startFlexibleUpdate() == AppUpdateResult.success;

  @override
  Future<void> completeFlexible() => InAppUpdate.completeFlexibleUpdate();
}

// ---------------------------------------------------------------------------
// Providers (each source is swappable in tests)
// ---------------------------------------------------------------------------

/// null off iOS/Android (desktop, web): no update checks at all.
final updatePlatformProvider = Provider<UpdatePlatform?>((ref) {
  if (kIsWeb) return null;
  return switch (defaultTargetPlatform) {
    TargetPlatform.iOS => UpdatePlatform.ios,
    TargetPlatform.android => UpdatePlatform.android,
    _ => null,
  };
});

final installedVersionProvider = FutureProvider<String?>((ref) async {
  try {
    return (await PackageInfo.fromPlatform()).version;
  } catch (_) {
    return null;
  }
});

final updatePolicyFetcherProvider =
    Provider<Future<UpdatePolicy?> Function(UpdatePlatform)>((ref) {
      final client = ref.watch(apiClientProvider);
      return (platform) => client.get<UpdatePolicy>(
        '/app/version',
        fromJson: (json) =>
            UpdatePolicy.fromJson(json as Map<String, dynamic>, platform),
      );
    });

/// The App Store's version of the app (Uzbekistan storefront).
final appStoreVersionFetcherProvider = Provider<Future<String?> Function()>((
  ref,
) {
  return () async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: updateCheckTimeout,
        receiveTimeout: updateCheckTimeout,
        responseType: ResponseType.plain,
      ),
    );
    final res = await dio.get<String>(
      'https://itunes.apple.com/lookup',
      queryParameters: {'bundleId': iosBundleId, 'country': 'uz'},
    );
    final body = jsonDecode(res.data ?? '') as Map<String, dynamic>;
    final results = body['results'];
    if (results is! List || results.isEmpty) return null;
    final version = (results.first as Map)['version'];
    return version is String ? version : null;
  };
});

final playUpdaterProvider = Provider<PlayUpdater>(
  (ref) => const InAppPlayUpdater(),
);

List<Uri> storeUrls(UpdatePlatform platform) => switch (platform) {
  UpdatePlatform.ios => [
    Uri.parse('itms-apps://apps.apple.com/app/id$appStoreId'),
    Uri.parse('https://apps.apple.com/app/id$appStoreId'),
  ],
  UpdatePlatform.android => [
    Uri.parse('market://details?id=$androidPackage'),
    Uri.parse('https://play.google.com/store/apps/details?id=$androidPackage'),
  ],
};

/// Opens the app's store page.
final storeOpenerProvider = Provider<Future<void> Function(UpdatePlatform)>((
  ref,
) {
  return (platform) async {
    final urls = storeUrls(platform);
    for (final url in urls) {
      try {
        if (await launchUrl(url, mode: LaunchMode.externalApplication)) {
          return;
        }
      } catch (_) {
        // Try the next form.
      }
    }
  };
});

/// The server policy for this platform; null when the check failed.
final updatePolicyProvider = FutureProvider<UpdatePolicy?>((ref) async {
  final platform = ref.watch(updatePlatformProvider);
  if (platform == null) return null;
  try {
    return await ref
        .watch(updatePolicyFetcherProvider)(platform)
        .timeout(updateCheckTimeout);
  } catch (_) {
    return null;
  }
});

/// True when the installed app is below the server's minimum.
final forcedUpdateProvider = FutureProvider<bool>((ref) async {
  final policy = await ref.watch(updatePolicyProvider.future);
  final installed = await ref.watch(installedVersionProvider.future);
  return isOlderThan(installed, policy?.minVersion);
});

/// Set once the soft check ran in this app run (Home is rebuilt on every tab
/// switch; the prompt belongs to the launch, not to each visit).
final softUpdateCheckedProvider = StateProvider<bool>((ref) => false);
