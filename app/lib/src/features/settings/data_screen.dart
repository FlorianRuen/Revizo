import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_data/revizo_data.dart';

import '../../../l10n/app_localizations.dart';
import '../../backup/automatic_backup.dart';
import '../../data/providers.dart';
import '../../notifications/reminder_scheduler.dart';
import '../../notifications/reminder_settings.dart';
import '../../routing/router.dart';
import '../../settings/app_settings.dart';
import '../../theme/tokens.dart';
import '../../updates/updates.dart';
import '../../widgets/common.dart';
import 'automatic_backup_section.dart';

/// How a file is saved: the system's save screen. A backup by default,
/// or another [mimeType] (the PDF history, spec 0022). False when the
/// person cancels. Tests replace it.
typedef SaveFile = Future<bool> Function({
  required String title,
  required String fileName,
  required Uint8List bytes,
  String mimeType,
});

/// How a backup file is chosen: the system's file picker. `null` when the
/// person cancels. Tests replace it.
typedef PickFile = Future<Uint8List?> Function({required String title});

final saveFileProvider = Provider<SaveFile>(
  (ref) =>
      ({
        required title,
        required fileName,
        required bytes,
        mimeType = 'application/json',
      }) async =>
          await FilePicker.saveFile(
            dialogTitle: title,
            fileName: fileName,
            mimeType: mimeType,
            bytes: bytes,
          ) !=
          null,
);

final pickFileProvider = Provider<PickFile>(
  (ref) => ({required title}) async {
    final picked = await FilePicker.pickFile(dialogTitle: title);
    return picked?.readAsBytes();
  },
);

/// Settings → Data and backup (spec 0008, ADR 0007).
class DataScreen extends ConsumerWidget {
  const DataScreen({super.key});

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final garage = await ref.read(repositoryProvider).loadGarage();
      final today = ref.read(clockProvider)();
      final text = BackupCodec.encode(garage, exportedAt: today);
      final saved = await ref.read(saveFileProvider)(
        title: l10n.backupAction,
        fileName: BackupCodec.fileName(today),
        bytes: Uint8List.fromList(utf8.encode(text)),
      );
      if (saved && context.mounted) showMessage(context, l10n.backupSaved);
    } on Object {
      if (context.mounted) showMessage(context, l10n.fileError);
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final Uint8List? bytes;
    try {
      bytes = await ref.read(pickFileProvider)(title: l10n.restoreAction);
    } on Object {
      if (context.mounted) showMessage(context, l10n.fileError);
      return;
    }
    if (bytes == null || !context.mounted) return;
    final Garage backup;
    try {
      backup = BackupCodec.decode(utf8.decode(bytes, allowMalformed: true));
    } on BackupException catch (error) {
      showMessage(context, switch (error.error) {
        BackupError.notABackup => l10n.restoreErrorNotBackup,
        BackupError.newerVersion => l10n.restoreErrorNewer,
        BackupError.invalid => l10n.restoreErrorInvalid,
      });
      return;
    }
    final current =
        (await ref.read(repositoryProvider).loadGarage()).vehicles.length;
    if (!context.mounted) return;
    final confirmed = await confirmDelete(
      context,
      title: l10n.restoreConfirmTitle,
      body: l10n.restoreConfirmBody(current, backup.vehicles.length),
      confirm: l10n.restoreConfirm,
    );
    if (!confirmed) return;
    await ref.read(repositoryProvider).replaceAll(backup);
    if (!context.mounted) return;
    showMessage(context, l10n.restoreDone);
    context.go(Routes.garage);
  }

  /// Spec 0008, R10 and R11: the data, then every device setting; the
  /// intro then starts as on a new install.
  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmDelete(
      context,
      title: l10n.resetTitle,
      body: l10n.resetBody,
      confirm: l10n.resetConfirm,
    );
    if (!confirmed) return;
    await ref.read(repositoryProvider).eraseEverything();
    // Spec 0017, R11: no reminder left.
    await ref.read(reminderSettingsProvider.notifier).reset();
    await ref.read(reminderSchedulerProvider).cancelAll();
    await ref.read(automaticUpdateChecksProvider.notifier).reset();
    // Spec 0030, R14: the files stay in the folder.
    await ref.read(automaticBackupProvider.notifier).reset();
    // Last: the intro comes back and the router leaves this screen.
    await ref.read(appSettingsProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget section({
      required String title,
      required String body,
      required Widget button,
    }) => Padding(
      padding: const EdgeInsets.all(Space.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: Space.xs),
          Text(body, style: muted),
          const SizedBox(height: Space.l),
          button,
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsData)),
      body: ListView(
        padding: withBottomInset(
          context,
          const EdgeInsets.symmetric(vertical: Space.s),
        ),
        children: [
          GroupCard(
            children: [
              section(
                title: l10n.backupTitle,
                body: l10n.backupBody,
                button: FilledButton.icon(
                  key: const Key('backup'),
                  onPressed: () => _backup(context, ref),
                  icon: const Icon(Icons.save_alt),
                  label: Text(l10n.backupAction),
                ),
              ),
              const Divider(indent: Space.l, endIndent: Space.l),
              const AutomaticBackupSection(),
              const Divider(indent: Space.l, endIndent: Space.l),
              section(
                title: l10n.restoreTitle,
                body: l10n.restoreBody,
                button: OutlinedButton.icon(
                  key: const Key('restore'),
                  onPressed: () => _restore(context, ref),
                  icon: const Icon(Icons.restore),
                  label: Text(l10n.restoreAction),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xxl),
          GroupCard(
            children: [
              ListTile(
                key: const Key('reset'),
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: theme.colorScheme.error,
                ),
                title: Text(
                  l10n.settingsReset,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                onTap: () => _reset(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
