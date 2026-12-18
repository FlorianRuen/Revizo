import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../../updates/updates.dart';
import 'intro_screen.dart';

/// Slide 4, "Free and up to date" (spec 0004, R5). In builds with the
/// updater it asks about automatic checks, with two buttons of the same
/// size; otherwise it has Continue. No answer checks during the intro.
class IntroLastSlide extends ConsumerWidget {
  const IntroLastSlide({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final updater = ref.watch(updaterEnabledProvider);
    final checks = ref.read(automaticUpdateChecksProvider.notifier);
    final Widget below;
    if (updater) {
      below = Column(
        children: [
          Text(
            l10n.updatesQuestion,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Space.l),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('updatesNotNow'),
                  onPressed: () async {
                    await checks.notNow();
                    onDone();
                  },
                  child: Text(l10n.updatesNotNow),
                ),
              ),
              const SizedBox(width: Space.m),
              Expanded(
                child: FilledButton(
                  key: const Key('updatesTurnOn'),
                  onPressed: () async {
                    await checks.turnOn();
                    onDone();
                  },
                  child: Text(l10n.updatesTurnOn),
                ),
              ),
            ],
          ),
        ],
      );
    } else {
      below = SizedBox(
        width: double.infinity,
        child: FilledButton(
          key: const Key('introContinue'),
          onPressed: onDone,
          child: Text(l10n.introContinue),
        ),
      );
    }
    return IntroSlideLayout(
      picture: const IntroLogo(),
      title: l10n.introUpdatesTitle,
      body: l10n.introUpdatesBody,
      below: below,
    );
  }
}
