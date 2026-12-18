/// What this build of Revizo is: its version, and whether it has the in-app
/// updater (docs/adr/0004-distribution-and-updates.md).
///
/// How to use it:
///
/// - About: `Text(ref.watch(currentVersionProvider))` shows `0.1.0` in a
///   release build, `dev` otherwise.
/// - Intro: ask the update question (see `automatic_checks.dart`) only when
///   `ref.watch(updaterEnabledProvider)` is true; otherwise keep Continue.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'release_version.dart';

/// Only the release workflow builds with `--dart-define=REVIZO_UPDATER=true`.
/// Store builds leave it off: there the updater is inert and hidden.
const _updaterBuildFlag = bool.fromEnvironment('REVIZO_UPDATER');

/// The installed version, from `--dart-define=REVIZO_VERSION=x.y.z`, as
/// About shows it; `dev` for a development build.
final currentVersionProvider = Provider<String>(
  (ref) => const String.fromEnvironment('REVIZO_VERSION', defaultValue: 'dev'),
);

/// Whether this build has the updater: a GitHub build (`REVIZO_UPDATER=true`),
/// on Android, with a real version number (a `dev` build never updates).
final updaterEnabledProvider = Provider<bool>(
  (ref) =>
      _updaterBuildFlag &&
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      ReleaseVersion.tryParse(ref.watch(currentVersionProvider)) != null,
);
