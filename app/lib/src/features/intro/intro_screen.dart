import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../brand/revizo_mark.dart';
import '../../settings/app_settings.dart';
import '../../theme/app_theme.dart';
import '../../theme/motion.dart';
import '../../theme/tokens.dart';
import 'intro_last_slide.dart';

/// The intro slides, once per phone (spec 0004). The last one is built by
/// [IntroLastSlide], which may ask about update checks.
class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  final _pages = PageController();
  int _page = 0;

  static const _count = 4;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish() => ref.read(appSettingsProvider.notifier).markIntroSeen();

  void _next() => _pages.nextPage(
    duration: Motion.of(context, Motion.medium),
    curve: Motion.curve,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final slides = [
      _Slide(
        picture: const _Picture(icon: Icons.build_circle_outlined),
        title: l10n.introGarageTitle,
        body: l10n.introGarageBody,
      ),
      _Slide(
        picture: const _Picture(icon: Icons.shopping_cart_outlined),
        title: l10n.introPartsTitle,
        body: l10n.introPartsBody,
      ),
      _Slide(
        picture: const _Picture(icon: Icons.phone_android_outlined),
        title: l10n.introOfflineTitle,
        body: l10n.introOfflineBody,
      ),
      IntroLastSlide(onDone: _finish),
    ];
    final last = _page == _count - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(Space.s),
                child: Visibility.maintain(
                  visible: !last,
                  child: TextButton(
                    key: const Key('introSkip'),
                    onPressed: () => _pages.animateToPage(
                      _count - 1,
                      duration: Motion.of(context, Motion.medium),
                      curve: Motion.curve,
                    ),
                    child: Text(l10n.introSkip),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (page) => setState(() => _page = page),
                children: slides,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _count; i++)
                  AnimatedContainer(
                    duration: Motion.of(context, Motion.short),
                    margin: const EdgeInsets.all(Space.xs),
                    width: i == _page ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(Space.screen),
              child: Visibility.maintain(
                visible: !last,
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('introNext'),
                    onPressed: last ? null : _next,
                    child: Text(l10n.introNext),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.picture,
    required this.title,
    required this.body,
  });

  final Widget picture;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) =>
      IntroSlideLayout(picture: picture, title: title, body: body);
}

/// The layout of a slide: a picture, a title, a text, and optionally
/// something under them.
class IntroSlideLayout extends StatelessWidget {
  const IntroSlideLayout({
    super.key,
    required this.picture,
    required this.title,
    required this.body,
    this.below,
  });

  final Widget picture;
  final String title;
  final String body;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: Space.xl),
      child: Column(
        children: [
          const SizedBox(height: Space.xl),
          picture,
          const SizedBox(height: Space.xxl),
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: Space.m),
          Text(
            body,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (below != null) ...[const SizedBox(height: Space.xl), below!],
          const SizedBox(height: Space.l),
        ],
      ),
    );
  }
}

/// A slide's picture: an icon on a petrol disc, circled by the amber dial.
class _Picture extends StatelessWidget {
  const _Picture({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 200,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 170,
          height: 170,
          decoration: const BoxDecoration(
            color: AppTheme.petrol,
            shape: BoxShape.circle,
          ),
        ),
        Icon(icon, size: 72, color: const Color(0xFFFFFFFF)),
        const CustomPaint(
          size: Size.square(200),
          painter: RevizoMarkPainter(widthFactor: 1, dialOnly: true),
        ),
      ],
    ),
  );
}

/// The logo, as the last slide's picture.
class IntroLogo extends StatelessWidget {
  const IntroLogo({super.key});

  @override
  Widget build(BuildContext context) => const RevizoLogo(size: 160);
}
