import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Revizo's root widget.
class RevizoApp extends StatelessWidget {
  const RevizoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(child: Text(AppLocalizations.of(context).comingSoon)),
        ),
      ),
    );
  }
}
