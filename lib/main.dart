import 'dart:math';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'game.dart';

const ink = Color(0xff111629);
const panel = Color(0xff242e49);
const white = Color(0xfff3f6ff);
const colors = [Color(0xff67efd2), Color(0xffffbb79), Color(0xffb7a5ff)];
const symbols = ['Circle', 'Square', 'Triangle'];
const logoPath = 'assets/branding/color-catch-logo.png';

void main() => runApp(const ColorCatch());

enum Page { home, game, about, privacy, terms, contact }

class ColorCatch extends StatefulWidget {
  const ColorCatch({super.key});

  @override
  State<ColorCatch> createState() => _ColorCatchState();
}

class _ColorCatchState extends State<ColorCatch>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final game = CatchGame();
  Page page = Page.home;
  late final Ticker ticker;
  Duration previous = Duration.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ticker = createTicker((elapsed) {
      final delta = (elapsed - previous).inMicroseconds / 1000000;
      previous = elapsed;
      setState(() => game.advance(delta));
      if (game.phase != Round.playing) ticker.stop();
    });
  }

  void open(Page next) {
    ticker.stop();
    setState(() => page = next);
  }

  void restart() {
    ticker.stop();
    setState(() {
      game.restart();
      page = Page.game;
    });
  }

  void play() {
    setState(game.play);
    if (game.phase == Round.playing && !ticker.isActive) {
      previous = Duration.zero;
      ticker.start();
    }
  }

  void pause() {
    ticker.stop();
    setState(game.pause);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed &&
        page == Page.game &&
        game.phase == Round.playing) {
      pause();
    }
  }

  @override
  void dispose() {
    ticker.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget button(String text, VoidCallback action, {bool primary = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Semantics(
          button: true,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: action,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: primary ? colors.first : panel,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 13,
                    horizontal: 18,
                  ),
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: primary ? ink : white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget label(String text, {double size = 16}) => Text(
    text,
    textAlign: TextAlign.center,
    style: TextStyle(fontSize: size, height: 1.4),
  );

  Widget menu(List<Widget> children) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    ),
  );

  Widget back() => button('Home', () => open(Page.home));

  Widget info(String title, Widget body) => menu([
    label(title, size: 30),
    const SizedBox(height: 16),
    body,
    const SizedBox(height: 16),
    back(),
  ]);

  Widget board() => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(10),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 14,
          children: [
            label('Score ${game.score}  |  Lives ${game.lives}'),
            label('Catch: ${symbols[game.target]}'),
            if (game.phase == Round.ready)
              button('Start', play, primary: true)
            else
              button('Pause', pause),
          ],
        ),
      ),
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = max(
              0.0,
              min(constraints.maxWidth - 20, constraints.maxHeight * .75),
            );
            void move(double localX) {
              if (width > 0) setState(() => game.move(localX * 360 / width));
            }

            return Center(
              child: SizedBox(
                width: width,
                height: width / .75,
                child: MouseRegion(
                  onHover: (event) => move(event.localPosition.dx),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanDown: (event) => move(event.localPosition.dx),
                    onPanUpdate: (event) => move(event.localPosition.dx),
                    child: CustomPaint(
                      painter: Board(
                        game.tray,
                        game.x,
                        game.y,
                        game.target,
                        game.shape,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      const Padding(
        padding: EdgeInsets.all(8),
        child: Text(
          'Move the tray to catch the matching shape.',
          textAlign: TextAlign.center,
        ),
      ),
    ],
  );

  Widget round() => switch (game.phase) {
    Round.ready || Round.playing => board(),
    Round.paused => menu([
      label('Paused', size: 32),
      button('Resume', play, primary: true),
      button('Restart', restart),
      back(),
    ]),
    Round.over => menu([
      label('Game Over', size: 32),
      label('Score: ${game.score}  |  Best: ${game.best}'),
      button('Play Again', restart, primary: true),
      back(),
    ]),
  };

  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: ink,
    title: 'Color Catch',
    debugShowCheckedModeBanner: false,
    builder: (context, child) => ColoredBox(
      color: ink,
      child: SafeArea(
        child: DefaultTextStyle(
          style: const TextStyle(color: white, fontSize: 16, height: 1.4),
          child: switch (page) {
            Page.home => menu([
              Center(
                child: Image.asset(
                  logoPath,
                  width: 120,
                  height: 120,
                  excludeFromSemantics: true,
                ),
              ),
              label('Color Catch', size: 40),
              label('Best this session: ${game.best}'),
              const SizedBox(height: 12),
              button('Play', restart, primary: true),
              button('About', () => open(Page.about)),
              button('Privacy Policy', () => open(Page.privacy)),
              button('Terms and Conditions', () => open(Page.terms)),
              button('Contact Us', () => open(Page.contact)),
            ]),
            Page.game => round(),
            Page.about => info(
              'About',
              const Text(
                'Color Catch 1.0.0\n\n'
                'Catch matching shapes and let the others pass. '
                'The target changes every five points.\n\n'
                'Published by MASHAWEER FOR DIGITAL PLLATFORMS',
              ),
            ),
            Page.privacy => info(
  'Privacy Policy',
  Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      button('Open Privacy Policy in browser', () async {
        await launchUrl(
          Uri.parse(
            'https://www.termsfeed.com/live/b261c1f1-1a61-4f2b-af5b-dc239c47e06e',
          ),
          mode: LaunchMode.externalApplication,
        );
      }),
      const SizedBox(height: 12),
      const LegalCopy('privacy'),
    ],
  ),
),
            Page.terms => info(
              'Terms and Conditions',
              const LegalCopy('terms'),
            ),
            Page.contact => info(
              'Contact Us',
              const Text(
                'For Color Catch support, email info@mashaweer.net.',
              ),
            ),
          },
        ),
      ),
    ),
  );
}

class LegalCopy extends StatefulWidget {
  const LegalCopy(this.document, {super.key});
  final String document;

  @override
  State<LegalCopy> createState() => _LegalCopyState();
}

class _LegalCopyState extends State<LegalCopy> {
  late Future<String> text = _load();

  Future<String> _load() =>
      rootBundle.loadString('assets/legal/${widget.document}.txt');

  @override
  void didUpdateWidget(covariant LegalCopy oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.document != oldWidget.document) text = _load();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
    future: text,
    builder: (context, snapshot) => Text(
      snapshot.data ??
          (snapshot.hasError ? 'This page could not be loaded.' : 'Loading…'),
    ),
  );
}

class Board extends CustomPainter {
  const Board(this.tray, this.x, this.y, this.target, this.shape);

  final double tray, x, y;
  final int target, shape;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 360, size.height / 480);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 360, 480),
        const Radius.circular(16),
      ),
      Paint()..color = panel,
    );
    final paint = Paint()..color = colors[shape];
    switch (shape) {
      case 0:
        canvas.drawCircle(Offset(x, y), 14, paint);
      case 1:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCircle(center: Offset(x, y), radius: 14),
            const Radius.circular(4),
          ),
          paint,
        );
      default:
        canvas.drawPath(
          Path()
            ..moveTo(x, y - 14)
            ..lineTo(x + 14, y + 14)
            ..lineTo(x - 14, y + 14)
            ..close(),
          paint,
        );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(tray, 450), width: 90, height: 18),
        const Radius.circular(9),
      ),
      Paint()..color = colors[target],
    );
  }

  @override
  bool shouldRepaint(covariant Board oldDelegate) =>
      tray != oldDelegate.tray ||
      x != oldDelegate.x ||
      y != oldDelegate.y ||
      target != oldDelegate.target ||
      shape != oldDelegate.shape;
}
