import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'automatic_checks.dart';
import 'release_notes.dart';
import 'release_notes_view.dart';
import 'update_controller.dart';
import 'update_service.dart';

/// The Updates row of Settings: the **Check automatically** switch and its
/// hint, then the update status, **Check**, What's new, download progress,
/// **Install** and errors. Nothing at all in builds without the updater.
///
/// How to use it: put `const UpdateTile()` in the Settings list, for
/// example above About. It needs no parameter; it reads and writes
/// `automaticUpdateChecksProvider` and drives `updateControllerProvider`.
/// Turning the switch on checks at once; **Check** checks once and leaves
/// the switch as it is.
class UpdateTile extends ConsumerWidget {
  const UpdateTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(updaterEnabledProvider)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(updateControllerProvider);
    final controller = ref.read(updateControllerProvider.notifier);
    final automatic = ref.watch(automaticUpdateChecksProvider).on;

    // On: a check at once, as Check does. Off: no more automatic checks; a
    // download in progress finishes.
    Future<void> setAutomatic(bool on) async {
      await ref.read(automaticUpdateChecksProvider.notifier).set(on: on);
      if (on) await controller.check();
    }

    final check = TextButton(
      onPressed: controller.check,
      child: Text(l10n.updateCheck),
    );

    final (icon, title, subtitle, actions) = switch (state) {
      UpdateIdle() => (
        Icons.system_update_rounded,
        l10n.updateTitle,
        Text(l10n.updateNotChecked),
        <Widget>[check],
      ),
      UpdateChecking() => (
        Icons.system_update_rounded,
        l10n.updateTitle,
        Text(l10n.updateChecking),
        const <Widget>[],
      ),
      UpdateUpToDate() => (
        Icons.check_circle_outline_rounded,
        l10n.updateTitle,
        Text(l10n.updateUpToDate),
        <Widget>[check],
      ),
      UpdateAvailable(:final update) => (
        Icons.system_update_rounded,
        l10n.updateAvailable('${update.version}'),
        null,
        <Widget>[
          TextButton(
            onPressed: () => _showReleaseNotes(context, update),
            child: Text(l10n.updateReleaseNotes),
          ),
          FilledButton(
            onPressed: controller.downloadAndInstall,
            child: Text(l10n.updateAction),
          ),
        ],
      ),
      UpdateDownloading(:final update, :final progress) => (
        Icons.downloading_rounded,
        l10n.updateDownloading('${update.version}'),
        Padding(
          padding: const EdgeInsets.only(top: Space.s),
          child: LinearProgressIndicator(value: progress),
        ),
        const <Widget>[],
      ),
      UpdateReadyToInstall(:final update, :final needsPermission) => (
        Icons.install_mobile_rounded,
        l10n.updateReady('${update.version}'),
        Text(
          needsPermission ? l10n.updatePermissionHint : l10n.updateInstallHint,
        ),
        <Widget>[
          FilledButton(
            onPressed: controller.install,
            child: Text(l10n.updateInstall),
          ),
        ],
      ),
      UpdateFailed(:final error, :final update) => (
        Icons.error_outline_rounded,
        update == null ? l10n.updateCheckFailed : l10n.updateFailed,
        Text(_errorMessage(l10n, error)),
        <Widget>[
          TextButton(
            onPressed: controller.retry,
            child: Text(l10n.updateRetry),
          ),
        ],
      ),
    };

    // The latest version's headline, in the app's language.
    final notes = switch (state) {
      UpdateAvailable(:final update) => switch (releaseNotesHeadline(
        update.release.notes,
        Localizations.localeOf(context).languageCode,
      )) {
        '' => null,
        final headline => headline,
      },
      _ => null,
    };

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            // Lined up with the status under it, which has an icon.
            secondary: const SizedBox(width: _IconSquare.size),
            title: Text(l10n.updateAutomatic),
            subtitle: Text(l10n.updateAutomaticHint),
            value: automatic,
            onChanged: setAutomatic,
          ),
          ListTile(
            leading: _IconSquare(
              icon,
              color: state is UpdateFailed ? theme.colorScheme.error : null,
            ),
            title: Text(title),
            subtitle:
                subtitle ??
                (notes == null
                    ? null
                    : Text(
                        notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      )),
            trailing: state is UpdateChecking
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
          ),
          if (actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.s),
              child: OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: Space.s,
                children: actions,
              ),
            ),
        ],
      ),
    );
  }

  static String _errorMessage(AppLocalizations l10n, UpdateException error) =>
      switch (error.kind) {
        UpdateErrorKind.network => l10n.updateErrorNetwork,
        UpdateErrorKind.rateLimited => l10n.updateErrorRateLimited,
        UpdateErrorKind.server => l10n.updateErrorServer(error.statusCode ?? 0),
        UpdateErrorKind.invalidRelease => l10n.updateErrorInvalidRelease,
        UpdateErrorKind.checksumMismatch => l10n.updateErrorChecksum,
        UpdateErrorKind.storage => l10n.updateErrorStorage,
        UpdateErrorKind.install => l10n.updateErrorInstall,
        UpdateErrorKind.unknown => l10n.updateErrorUnknown,
      };

  static Future<void> _showReleaseNotes(
    BuildContext context,
    AvailableUpdate update,
  ) {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${l10n.updateReleaseNotes} · ${update.version}'),
        content: SingleChildScrollView(
          child: ReleaseNotesView(
            releases: update.newReleases.isEmpty
                ? [update.release]
                : update.newReleases,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    );
  }
}

/// An icon on a rounded square, as in the other rows of Settings.
class _IconSquare extends StatelessWidget {
  const _IconSquare(this.icon, {this.color});

  static const double size = 36;

  final IconData icon;

  /// The icon's colour; the primary colour by default.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = color ?? scheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Radii.iconSquare),
      ),
      child: Icon(icon, size: 20, color: foreground),
    );
  }
}
