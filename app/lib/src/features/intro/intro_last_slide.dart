import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import 'intro_screen.dart';

/// Slide 4, "Free and up to date" (spec 0004).
class IntroLastSlide extends ConsumerWidget {
  const IntroLastSlide({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return IntroSlideLayout(
      picture: const IntroLogo(),
      title: l10n.introOfflineTitle,
      body: l10n.introOfflineBody,
      below: Padding(
        padding: const EdgeInsets.only(top: Space.s),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const Key('introContinue'),
            onPressed: onDone,
            child: Text(l10n.introContinue),
          ),
        ),
      ),
    );
  }
}
