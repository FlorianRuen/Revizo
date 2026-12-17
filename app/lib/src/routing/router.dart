import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

abstract final class Routes {
  static const garage = '/';
}

GoRouter buildRouter(WidgetRef ref) => GoRouter(
  initialLocation: Routes.garage,
  routes: [
    GoRoute(
      path: Routes.garage,
      builder: (context, state) => Scaffold(
        body: Center(child: Text(AppLocalizations.of(context).comingSoon)),
      ),
    ),
  ],
);
