import 'package:revizo/src/updates/release_notes.dart';
import 'package:flutter_test/flutter_test.dart';

/// Notes as the release workflow publishes them.
const _published = '''
Revizo 0.4.0: part references

- Save a part's reference: each car keeps **what you
  fitted**.
- Fix: the mileage is rounded again.

Already using Revizo? Your log does not change.

---

Revizo 0.4.0 : références de pièces

- Enregistrez la référence d'une pièce : chaque voiture garde **ce que vous avez monté**.
- Correction : le kilométrage est de nouveau arrondi.

Vous utilisez déjà Revizo ? Votre carnet ne change pas.

---

## Screens

<img src="https://raw.githubusercontent.com/FlorianRuen/Revizo/v0.4.0/docs/screenshots/en/light/home.png" width="270" alt="home">
''';

String _kinds(List<ReleaseNotesBlock> blocks) =>
    blocks.map((b) => b.kind.name).join(', ');

void main() {
  group('releaseNotesPart', () {
    test('takes the English part in English, the French one in French', () {
      expect(
        releaseNotesPart(_published, 'en'),
        startsWith('Revizo 0.4.0: part references'),
      );
      expect(
        releaseNotesPart(_published, 'en'),
        endsWith('Your log does not change.'),
      );
      expect(
        releaseNotesPart(_published, 'fr'),
        startsWith('Revizo 0.4.0 : références de pièces'),
      );
      expect(
        releaseNotesPart(_published, 'fr'),
        endsWith('Votre carnet ne change pas.'),
      );
    });

    test('never shows the Screens part', () {
      for (final language in ['en', 'fr', 'de']) {
        expect(releaseNotesPart(_published, language), isNot(contains('img')));
      }
    });

    test('falls back to English when there is no French part', () {
      const english = 'Revizo 0.1.0: first\n\n- One\n\n---\n\n';
      expect(releaseNotesPart(english, 'fr'), 'Revizo 0.1.0: first\n\n- One');
      expect(releaseNotesPart(_published, 'de'), startsWith('Revizo 0.4.0:'));
    });

    test('keeps notes without a rule whole', () {
      const old = '## What’s Changed\n* chore: bootstrap\n';
      expect(releaseNotesPart(old, 'fr'), old.trim());
    });
  });

  group('parseReleaseNotes', () {
    test('reads the headline, the bullets and the paragraph', () {
      final blocks = parseReleaseNotes(releaseNotesPart(_published, 'en'));
      expect(_kinds(blocks), 'headline, bullet, bullet, paragraph');
      expect(blocks[0].text, 'Revizo 0.4.0: part references');
      expect(
        blocks[1].text,
        "Save a part's reference: each car keeps what you fitted.",
      );
      expect(blocks[1].spans, const [
        ReleaseNotesSpan("Save a part's reference: each car keeps "),
        ReleaseNotesSpan('what you fitted', bold: true),
        ReleaseNotesSpan('.'),
      ]);
      expect(blocks[3].text, 'Already using Revizo? Your log does not change.');
    });

    test('shows no Markdown symbol (AC8)', () {
      const markdown = '''
## What’s Changed
* chore: bootstrap by @someone in https://github.com/x/pull/1
- see [the guide](https://example.com/guide) and `code`
![logo](https://example.com/logo.png)

**Full Changelog**: https://github.com/x/commits/v0.1.0
''';
      final blocks = parseReleaseNotes(markdown);
      expect(_kinds(blocks), 'heading, bullet, bullet, paragraph');
      final text = blocks.map((b) => b.text).join('\n');
      expect(text, isNot(contains('#')));
      expect(text, isNot(contains('**')));
      expect(text, isNot(contains('](')));
      expect(text, isNot(contains('`')));
      expect(blocks[0].text, 'What’s Changed');
      expect(blocks[2].text, 'see the guide and code');
      expect(
        blocks[3].spans.first,
        const ReleaseNotesSpan('Full Changelog', bold: true),
      );
    });

    test('is empty for empty notes', () {
      expect(parseReleaseNotes(''), isEmpty);
      expect(parseReleaseNotes('\n\n'), isEmpty);
    });
  });

  test('releaseNotesHeadline gives the line to preview', () {
    expect(
      releaseNotesHeadline(_published, 'fr'),
      'Revizo 0.4.0 : références de pièces',
    );
    expect(
      releaseNotesHeadline(_published, 'en'),
      'Revizo 0.4.0: part references',
    );
    expect(releaseNotesHeadline('- Only a bullet', 'en'), 'Only a bullet');
    expect(releaseNotesHeadline('', 'en'), isEmpty);
  });
}
