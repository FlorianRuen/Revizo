// The images that present Revizo on GitHub, composed from the committed
// screenshots: the social preview (links shared on Mastodon, Reddit…) and
// the READMEs' banners.
//
// Not a `_test.dart` file, so CI does not render it: a changed screen does
// not make these images out of date. To render them again, from `app/`:
//
//     flutter test test_screenshots/social_preview.dart --update-goldens
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/brand/revizo_mark.dart';

typedef _Texts = ({String tagline, List<String> promises, String footer});

const _texts = <String, _Texts>{
  'en': (
    tagline: 'The maintenance log\nof your cars.',
    promises: ['Offline', 'No account', 'No tracking'],
    footer: 'Android · GPL-3.0',
  ),
  'fr': (
    tagline: "Le carnet d'entretien\nde vos voitures.",
    promises: ['Hors ligne', 'Sans compte', 'Sans pistage'],
    footer: 'Android · GPL-3.0',
  ),
};

typedef _Colours = ({
  Color background,
  Color name,
  Color text,
  Color muted,
  Color accent,
  Color frame,
});

/// The app's own colours (AppTheme), light and dark.
const _colours = <String, _Colours>{
  'light': (
    background: Color(0xFFF3F1EC),
    name: Color(0xFF0D3B44),
    text: Color(0xFF121A1C),
    muted: Color(0xFF55625F),
    accent: Color(0xFF10535F),
    frame: Color(0xFFD3D0C8),
  ),
  'dark': (
    background: Color(0xFF0B1113),
    name: Color(0xFFF3F1EC),
    text: Color(0xFFECF1F2),
    muted: Color(0xFFA2B1B4),
    accent: Color(0xFF7CCAD6),
    frame: Color(0xFF2F3C40),
  ),
};

const _screens = ['garage', 'vehicle', 'part'];

void main() {
  // GitHub asks for 1280 × 640 for the social preview.
  _render('social-preview', 'en', 'light', const Size(1280, 640));
  for (final language in _texts.keys) {
    for (final theme in _colours.keys) {
      _render(
        'banner-$language-$theme',
        language,
        theme,
        const Size(1280, 560),
      );
    }
  }
}

void _render(String name, String language, String theme, Size size) {
  testWidgets(name, (tester) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final screens = await tester.runAsync(
      () => Future.wait([
        for (final screen in _screens)
          _load('../docs/screenshots/$language/$theme/$screen.png'),
      ]),
    );
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: key,
          child: _Presentation(
            texts: _texts[language]!,
            colours: _colours[theme]!,
            screens: screens!,
          ),
        ),
      ),
    );
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(key),
    );
    final image = await tester.runAsync(boundary.toImage);
    addTearDown(image!.dispose);
    await expectLater(image, matchesGoldenFile('../../docs/brand/$name.png'));
  });
}

Future<ui.Image> _load(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  return (await codec.getNextFrame()).image;
}

class _Presentation extends StatelessWidget {
  const _Presentation({
    required this.texts,
    required this.colours,
    required this.screens,
  });

  final _Texts texts;
  final _Colours colours;
  final List<ui.Image> screens;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: colours.background,
    child: Padding(
      padding: const EdgeInsets.only(left: 60, right: 54),
      child: Row(
        children: [
          Expanded(child: _words()),
          for (final screen in screens) ...[
            const SizedBox(width: 19),
            _phone(screen),
          ],
        ],
      ),
    ),
  );

  Widget _words() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const CustomPaint(
            size: Size.square(84),
            painter: RevizoTilePainter(),
          ),
          const SizedBox(width: 20),
          _text('Revizo', 68, FontWeight.w800, colours.name, spacing: -1.4),
        ],
      ),
      const SizedBox(height: 34),
      _text(texts.tagline, 33, FontWeight.w600, colours.text, height: 1.3),
      const SizedBox(height: 26),
      for (final promise in texts.promises)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Color(0xFFF2A93B),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 14),
              _text(promise, 26, FontWeight.w400, colours.muted, height: 1.3),
            ],
          ),
        ),
      const SizedBox(height: 18),
      _text(texts.footer, 22, FontWeight.w600, colours.accent),
    ],
  );

  Widget _text(
    String text,
    double size,
    FontWeight weight,
    Color colour, {
    double height = 1,
    double spacing = 0,
  }) => Text(
    text,
    softWrap: false,
    style: TextStyle(
      fontFamily: 'Archivo',
      fontSize: size,
      fontWeight: weight,
      color: colour,
      height: height,
      letterSpacing: spacing,
    ),
  );

  /// A screen in a thin frame, cut at the bottom rather than shrunk.
  Widget _phone(ui.Image screen) => Container(
    width: 246,
    margin: const EdgeInsets.symmetric(vertical: 48),
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: colours.frame, width: 2),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox.expand(
        child: RawImage(
          image: screen,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.medium,
        ),
      ),
    ),
  );
}
