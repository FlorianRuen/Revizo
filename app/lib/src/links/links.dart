import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [uri] in another app, the browser (ADR 0006): never a WebView in
/// Revizo. False when no app could open it. Tests replace it.
typedef OpenLink = Future<bool> Function(Uri uri);

Future<bool> _openExternally(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}

final openLinkProvider = Provider<OpenLink>((ref) => _openExternally);

/// Revizo's pages on GitHub.
abstract final class RevizoLinks {
  static final repository = Uri.parse('https://github.com/FlorianRuen/Revizo');

  /// The bug report form, with [version] filled in.
  static Uri bugReport(String version) =>
      Uri.parse('https://github.com/FlorianRuen/Revizo/issues/new').replace(
        queryParameters: {'template': 'bug_report.yml', 'version': version},
      );

  /// The guide of the automatic backup (spec 0030, R2), in French or, for
  /// any other language, in English.
  static Uri automaticBackupGuide(String languageCode) => Uri.parse(
    'https://github.com/FlorianRuen/Revizo/blob/main/docs/'
    'AUTOMATIC_BACKUP${languageCode == 'fr' ? '.fr' : ''}.md',
  );
  static final featureRequest = Uri.parse(
    'https://github.com/FlorianRuen/Revizo/issues/new?template=feature_request.yml',
  );

  /// The feature request form, with [title] filled in.
  static Uri featureRequestTitled(String title) => featureRequest.replace(
    queryParameters: {...featureRequest.queryParameters, 'title': title},
  );
}
