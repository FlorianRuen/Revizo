import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../backup/automatic_backup.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../links/links.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';

/// **Automatic backup**, in Data and backup (spec 0030).
class AutomaticBackupSection extends ConsumerWidget {
  const AutomaticBackupSection({super.key});

  /// R2, R3: where to find an online folder, then Android's picker.
  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final goOn = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.autoBackupHowTitle),
        content: Text(l10n.autoBackupHowBody),
        actions: [
          TextButton(
            key: const Key('autoBackupHow'),
            onPressed: () => _openGuide(context, ref),
            child: Text(l10n.autoBackupHowLink),
          ),
          FilledButton(
            key: const Key('autoBackupContinue'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.autoBackupContinue),
          ),
        ],
      ),
    );
    if (goOn != true) return;
    final choice = await ref.read(automaticBackupProvider.notifier).choose();
    if (!context.mounted) return;
    switch (choice) {
      case FolderChoice.cancelled:
        break;
      case FolderChoice.refused:
        showMessage(context, l10n.autoBackupFolderRefused);
      case FolderChoice.on:
        showMessage(context, l10n.autoBackupOn);
    }
  }

  Future<void> _openGuide(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final opened = await ref.read(openLinkProvider)(
      RevizoLinks.automaticBackupGuide(language),
    );
    if (!opened && context.mounted) showMessage(context, l10n.openLinkFailed);
  }

  Future<void> _turnOff(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    await ref.read(automaticBackupProvider.notifier).turnOff();
    if (context.mounted) showMessage(context, l10n.autoBackupOff);
  }

  Future<void> _chooseKept(BuildContext context, WidgetRef ref) async {
    final kept = await showDialog<BackupsKept>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return SimpleDialog(
          title: Text(l10n.autoBackupKept),
          children: [
            RadioGroup<BackupsKept>(
              groupValue: ref.read(automaticBackupProvider).kept,
              onChanged: (kept) => Navigator.of(context).pop(kept),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final kept in BackupsKept.values)
                    RadioListTile<BackupsKept>(
                      key: Key('kept-${kept.key}'),
                      value: kept,
                      title: Text(_keptLabel(l10n, kept)),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
    if (kept != null) {
      await ref.read(automaticBackupProvider.notifier).setKept(kept);
    }
  }

  static String _keptLabel(AppLocalizations l10n, BackupsKept kept) =>
      switch (kept) {
        BackupsKept.lastDays => l10n.autoBackupKeptDays,
        BackupsKept.onlyLatest => l10n.autoBackupKeptLatest,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final backup = ref.watch(automaticBackupProvider);
    final folder = backup.folder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.autoBackupTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: Space.xs),
              if (folder == null)
                Text(l10n.autoBackupBody, style: muted)
              else ...[
                if (folder.name case final name?)
                  Text(
                    l10n.autoBackupFolder(name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (folder.onPhone)
                  _Line(
                    l10n.autoBackupPhoneOnly,
                    icon: Icons.warning_amber,
                    color: theme.colorScheme.tertiary,
                  )
                else if (folder.app case final app?)
                  Text(l10n.autoBackupInApp(app), style: muted),
                const SizedBox(height: Space.s),
                ..._status(context, ref, backup),
              ],
            ],
          ),
        ),
        if (folder != null)
          ListTile(
            key: const Key('autoBackupKept'),
            contentPadding: const EdgeInsets.symmetric(horizontal: Space.l),
            title: Text(l10n.autoBackupKept),
            subtitle: Text(_keptLabel(l10n, backup.kept)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _chooseKept(context, ref),
          ),
        if (backup.busy)
          const Padding(
            padding: EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, 0),
            child: LinearProgressIndicator(),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            Space.l,
            folder == null ? Space.l : Space.s,
            Space.l,
            Space.l,
          ),
          child: Wrap(
            spacing: Space.s,
            runSpacing: Space.s,
            children: [
              OutlinedButton.icon(
                key: const Key('autoBackupChoose'),
                onPressed: backup.busy ? null : () => _choose(context, ref),
                icon: const Icon(Icons.folder_open),
                label: Text(
                  folder == null
                      ? l10n.autoBackupChoose
                      : l10n.autoBackupChange,
                ),
              ),
              if (folder != null)
                TextButton(
                  key: const Key('autoBackupTurnOff'),
                  onPressed: backup.busy ? null : () => _turnOff(context, ref),
                  child: Text(l10n.autoBackupTurnOff),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// R4, R11, R12: the last backup, and what is wrong.
  List<Widget> _status(
    BuildContext context,
    WidgetRef ref,
    AutomaticBackup backup,
  ) {
    final l10n = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    final missingSince = backup.missingSince;
    return [
      Text(switch (backup.last) {
        null => l10n.autoBackupNone,
        final last => l10n.autoBackupLast(
          formatLongDate(context, CalendarDate.fromDateTime(last)),
          formatTime(context, last),
        ),
      }),
      if (missingSince != null && backup.isLate(ref.read(clockProvider)())) ...[
        _Line(
          l10n.autoBackupLate(formatLongDate(context, missingSince)),
          icon: Icons.sync_problem,
          color: error,
          textColor: error,
        ),
        Text(l10n.autoBackupFailing, style: TextStyle(color: error)),
      ] else if (backup.waitingSince != null)
        Text(l10n.autoBackupPending),
    ];
  }
}

/// A line of text after an icon.
class _Line extends StatelessWidget {
  const _Line(
    this.text, {
    required this.icon,
    required this.color,
    this.textColor,
  });

  final String text;
  final IconData icon;
  final Color color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: Space.s),
        Expanded(
          child: Text(text, style: TextStyle(color: textColor)),
        ),
      ],
    ),
  );
}
