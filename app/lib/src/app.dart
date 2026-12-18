import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'routing/router.dart';
import 'settings/app_settings.dart';
import 'theme/app_theme.dart';
import 'updates/updates.dart';

/// Revizo's root widget.
class RevizoApp extends ConsumerStatefulWidget {
  const RevizoApp({super.key});

  @override
  ConsumerState<RevizoApp> createState() => _RevizoAppState();
}

class _RevizoAppState extends ConsumerState<RevizoApp> {
  // Kept across rebuilds so that changing the theme or the language keeps
  // the current screen.
  late final GoRouter _router = buildRouter(ref);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
      builder: (context, child) => UpdatePrompt(
        onUpdate: () => _router.go(Routes.settings),
        child: child!,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
