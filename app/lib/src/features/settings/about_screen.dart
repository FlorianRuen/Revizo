import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../brand/revizo_mark.dart';
import '../../links/links.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';

/// The version this build was made from: the release's version, or `dev`.
const appVersion = String.fromEnvironment(
  'REVIZO_VERSION',
  defaultValue: 'dev',
);

/// Settings → About (spec 0008).
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Future<void> open(Uri uri) async {
      final opened = await ref.read(openLinkProvider)(uri);
      if (!opened && context.mounted) {
        showMessage(context, l10n.openLinkFailed);
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsAbout)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.xxl),
        children: [
          const SizedBox(height: Space.l),
          const Center(child: RevizoLogo(size: 88)),
          const SizedBox(height: Space.l),
          Text(
            l10n.appTitle,
            style: theme.textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          Text(
            l10n.aboutVersion(appVersion),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          Padding(
            padding: const EdgeInsets.all(Space.screen),
            child: Text(
              l10n.aboutTagline,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
          SectionLabel(l10n.aboutPrivacyTitle),
          GroupCard(
            children: [
              Padding(
                padding: const EdgeInsets.all(Space.l),
                child: Text(l10n.aboutPrivacyBody),
              ),
            ],
          ),
          const SizedBox(height: Space.l),
          GroupCard(
            children: [
              ListTile(
                leading: const Icon(Icons.code),
                title: Text(l10n.aboutSource),
                subtitle: Text(l10n.aboutLicense),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => open(RevizoLinks.repository),
              ),
              const Divider(indent: Space.l, endIndent: Space.l),
              ListTile(
                leading: const Icon(Icons.bug_report_outlined),
                title: Text(l10n.aboutReportBug),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => open(RevizoLinks.bugReport),
              ),
              const Divider(indent: Space.l, endIndent: Space.l),
              ListTile(
                leading: const Icon(Icons.lightbulb_outline),
                title: Text(l10n.aboutSuggest),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => open(RevizoLinks.featureRequest),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
