// Modified 2026-11-30: Lumen Tiles mobile experience.
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller.dart';
import 'auth/auth_service.dart';
import 'auth/auth_screens.dart';
import 'auth/session_app.dart';
import 'legal.dart';
import 'game.dart';
import 'storage.dart';
import 'monetization.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final ads = Ads();
  final purchases = Purchases(
    sandbox: const bool.fromEnvironment('IAP_SANDBOX'),
  );
  purchases.addListener(() => ads.setRemoved(purchases.removed));
  final auth = await initializeGameAuth();
  final base = AppController(GameStore(prefs), ads: ads, purchases: purchases);
  runApp(SessionApp(base: base, auth: auth, preferences: prefs));
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    unawaited(ads.initialize());
    unawaited(purchases.initialize());
  }
}

class LumenApp extends StatelessWidget {
  const LumenApp({super.key, required this.controller, this.auth, this.entry});
  final GameAuth? auth;
  final Widget? entry;
  final AppController controller;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final dark = controller.theme != 'light';
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Lumen Tiles · 2048',
        theme: ThemeData(
          useMaterial3: true,
          brightness: dark ? Brightness.dark : Brightness.light,
          colorSchemeSeed: const Color(0xff65d9be),
          scaffoldBackgroundColor: controller.theme == 'amoled'
              ? Colors.black
              : dark
              ? const Color(0xff101c25)
              : const Color(0xfff1f5ef),
          cardTheme: const CardThemeData(elevation: 0),
          fontFamily: 'sans',
        ),
        home: entry ?? Home(controller: controller),
        builder: (context, child) => AuthScope(auth: auth, child: child!),
      );
    },
  );
}

class Home extends StatelessWidget {
  const Home({super.key, required this.controller});
  final AppController controller;
  @override
  Widget build(BuildContext context) => Shell(
    title: 'LUMEN TILES',
    children: [
      const SizedBox(height: 40),
      const Icon(Icons.auto_awesome, size: 48, color: Color(0xff65d9be)),
      const Text(
        '2048',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 88,
          fontWeight: FontWeight.w900,
          letterSpacing: -5,
        ),
      ),
      const Text(
        'A little focus. A brighter mind.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 36),
      FilledButton.icon(
        onPressed: () {
          controller.select('classic');
          open(context, Play(controller: controller));
        },
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('Continue classic'),
      ),
      OutlinedButton(
        onPressed: () => open(context, Modes(controller: controller)),
        child: const Text('Choose a mode'),
      ),
      OutlinedButton.icon(
        onPressed: () {
          controller.select('daily');
          open(context, Play(controller: controller));
        },
        icon: const Icon(Icons.today),
        label: const Text('Daily challenge'),
      ),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          TextButton(
            onPressed: () => open(context, Stats(controller: controller)),
            child: const Text('Your journey'),
          ),
          TextButton(
            onPressed: () => open(context, Settings(controller: controller)),
            child: const Text('Settings'),
          ),
          TextButton(
            onPressed: () => open(context, const Help()),
            child: const Text('How to play'),
          ),
        ],
      ),
      const SizedBox(height: 24),
      const Text(
        'OFFLINE BY DESIGN',
        textAlign: TextAlign.center,
        style: TextStyle(letterSpacing: 3, fontSize: 11),
      ),
    ],
  );
}

void open(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

class Shell extends StatelessWidget {
  const Shell({
    super.key,
    required this.title,
    required this.children,
    this.actions,
  });
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          letterSpacing: 2,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: actions,
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: children,
          ),
        ),
      ),
    ),
  );
}

class Modes extends StatelessWidget {
  const Modes({super.key, required this.controller});
  final AppController controller;
  @override
  Widget build(BuildContext context) => Shell(
    title: 'FIND YOUR FLOW',
    children: [
      for (final entry in AppController.modes.entries)
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Icon(entry.key == 'daily' ? Icons.today : Icons.grid_view),
            title: Text(
              '${entry.key.toUpperCase()} · ${entry.value} × ${entry.value}',
            ),
            subtitle: Text(
              entry.key == 'daily'
                  ? 'Same UTC puzzle for everyone. Reach 2048.'
                  : 'Best: ${controller.stats['best.${entry.key}'] ?? 0}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              controller.select(entry.key);
              open(context, Play(controller: controller));
            },
          ),
        ),
    ],
  );
}

class Play extends StatefulWidget {
  const Play({super.key, required this.controller});
  final AppController controller;
  @override
  State<Play> createState() => _PlayState();
}

class _PlayState extends State<Play> with WidgetsBindingObserver {
  AppController get c => widget.controller;
  Offset drag = Offset.zero;
  int? boardPointer;
  bool animating = false, dialogOpen = false;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    c.addListener(refresh);
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    timer?.cancel();
    c.removeListener(refresh);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      c.paused = true;
      c.persist();
    } else if (mounted) {
      if (dialogOpen) {
        c.paused = false;
      } else {
        pause();
      }
    }
  }

  Future<void> pause() async {
    if (dialogOpen) return;
    c.paused = true;
    dialogOpen = true;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Take a breath'),
        content: const Text('Your game is saved. Ready when you are.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Resume'),
          ),
        ],
      ),
    );
    dialogOpen = false;
    c.paused = false;
  }

  Future<void> restart() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Start fresh?'),
        content: const Text(
          'This board and its undo history will be replaced. Your best score stays.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep playing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Restart'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) c.restart();
  }

  void move(Direction direction) {
    if (animating || dialogOpen || !c.move(direction)) return;
    if (c.haptics) HapticFeedback.lightImpact();
    if (c.sound && c.game.merged.isNotEmpty) {
      SystemSound.play(SystemSoundType.click);
    }
    setState(() => animating = true);
    timer = Timer(const Duration(milliseconds: 160), () {
      if (!mounted) return;
      setState(() => animating = false);
      endMove();
    });
  }

  Future<void> endMove() async {
    if (c.game.won && !c.game.celebrated) {
      c.celebrate();
      dialogOpen = true;
      await showDialog<void>(
        context: context,
        builder: (ctx) => Stack(
          children: [
            const Positioned.fill(child: IgnorePointer(child: Confetti())),
            AlertDialog(
              title: const Text('A brilliant 2048!'),
              content: const Text(
                'You found your flow. Keep going for 4096 and beyond.',
              ),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Keep glowing'),
                ),
              ],
            ),
          ],
        ),
      );
      dialogOpen = false;
    } else if (c.game.over) {
      dialogOpen = true;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Every move matters'),
          content: Text(
            'Final score: ${c.game.score}\nTake what you learned into your next game.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('View board'),
            ),
            FilledButton(
              onPressed: () {
                c.restart();
                Navigator.pop(ctx);
              },
              child: const Text('Play again'),
            ),
          ],
        ),
      );
      if (mounted) await c.ads?.completedGame();
      dialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) c.persist();
    },
    child: Shell(
      title: c.mode.toUpperCase(),
      actions: [
        IconButton(
          tooltip: 'Pause',
          onPressed: pause,
          icon: const Icon(Icons.pause_rounded),
        ),
      ],
      children: [
        Row(
          children: [
            Expanded(
              child: Score(label: 'SCORE', value: c.game.score),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Score(label: 'PERSONAL BEST', value: c.game.best),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          c.mode == 'daily'
              ? 'DAILY · ${c.saveKey.substring(6)} UTC'
              : 'MAKE SPACE FOR SOMETHING BRIGHTER',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, letterSpacing: 1.5),
        ),
        const SizedBox(height: 16),
        RawGestureDetector(
          gestures: {
            EagerGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                  () => EagerGestureRecognizer(),
                  (_) {},
                ),
          },
          child: Listener(
            onPointerDown: (e) {
              if (boardPointer == null) {
                boardPointer = e.pointer;
                drag = Offset.zero;
              }
            },
            onPointerMove: (e) {
              if (boardPointer == e.pointer) drag += e.delta;
            },
            onPointerCancel: (e) {
              if (boardPointer == e.pointer) boardPointer = null;
            },
            onPointerUp: (e) {
              if (boardPointer != e.pointer) return;
              boardPointer = null;
              if (drag.distance < 24) return;
              move(
                drag.dx.abs() > drag.dy.abs()
                    ? (drag.dx > 0 ? Direction.right : Direction.left)
                    : (drag.dy > 0 ? Direction.down : Direction.up),
              );
            },
            child: Semantics(
              label:
                  '${c.game.size} by ${c.game.size} board. Swipe or use direction buttons to merge.',
              child: Board(game: c.game, animating: animating),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          c.game.over
              ? 'No moves remain. Undo or start fresh.'
              : 'Swipe. Merge. Find your flow.',
          textAlign: TextAlign.center,
        ),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: !animating && c.undos > 0 && c.game.previous != null
                  ? c.undo
                  : null,
              icon: const Icon(Icons.undo),
              label: Text('Undo (${c.undos})'),
            ),
            TextButton.icon(
              onPressed: animating ? null : restart,
              icon: const Icon(Icons.refresh),
              label: const Text('Restart'),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (final d in Direction.values)
              IconButton(
                tooltip: 'Move ${d.name}',
                onPressed: () => move(d),
                icon: Icon(switch (d) {
                  Direction.left => Icons.arrow_back,
                  Direction.right => Icons.arrow_forward,
                  Direction.up => Icons.arrow_upward,
                  Direction.down => Icons.arrow_downward,
                }),
              ),
          ],
        ),
        if (c.ads != null)
          ListenableBuilder(
            listenable: c.ads!,
            builder: (context, _) => Column(
              children: [
                if (c.game.previous != null && c.undos == 0)
                  TextButton(
                    onPressed: c.ads!.rewardReady
                        ? () => c.ads!.reward(c.rewardUndo)
                        : null,
                    child: const Text('Watch a video · +1 undo'),
                  ),
                if (c.game.over && !c.game.secondChanceUsed)
                  TextButton(
                    onPressed: c.ads!.rewardReady
                        ? () => c.ads!.reward(c.rewardSecondChance)
                        : null,
                    child: const Text('Watch a video · second chance'),
                  ),
                if (c.ads!.allowed && !c.ads!.removed)
                  Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: AdaptiveBanner(ads: c.ads!),
                  ),
              ],
            ),
          ),
        if (c.store.error != null)
          Text(c.store.error!, textAlign: TextAlign.center),
      ],
    ),
  );
}

class Score extends StatelessWidget {
  const Score({super.key, required this.label, required this.value});
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 10, letterSpacing: 1.5)),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Text(
              '$value',
              key: ValueKey(value),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    ),
  );
}

class Board extends StatelessWidget {
  const Board({super.key, required this.game, required this.animating});
  final Game game;
  final bool animating;
  Color color(int n) => switch (n) {
    2 => const Color(0xffcdece1),
    4 => const Color(0xff96dfca),
    8 => const Color(0xff65d9be),
    16 => const Color(0xff67bdd6),
    32 => const Color(0xff91b7ed),
    64 => const Color(0xffb3a6e5),
    128 => const Color(0xffdda6cb),
    256 => const Color(0xffefa58e),
    512 => const Color(0xffefbe73),
    _ => const Color(0xfff4da79),
  };
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 7.0;
          final cell =
              (constraints.maxWidth - gap * (game.size + 1)) / game.size;
          Widget tile(int i, int value) => Positioned(
            left: gap + (i % game.size) * (cell + gap),
            top: gap + (i ~/ game.size) * (cell + gap),
            width: cell,
            height: cell,
            child: TweenAnimationBuilder<double>(
              key: ValueKey('$i:$value:${game.moves}'),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              tween: Tween(
                begin: value != 0 && game.spawned == i
                    ? 0.35
                    : value != 0 && game.merged.contains(i)
                    ? 1.14
                    : 1.0,
                end: 1.0,
              ),
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Semantics(
                label: value == 0 ? 'Empty' : 'Tile $value',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: value == 0
                        ? Theme.of(context).colorScheme.surfaceContainerHighest
                        : color(value),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: FittedBox(
                        child: Text(
                          value == 0 ? '' : '$value',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: value == 0 ? null : const Color(0xff162e35),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          return DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Stack(
              children: [
                for (var i = 0; i < game.board.length; i++) tile(i, 0),
                if (animating && !MediaQuery.disableAnimationsOf(context))
                  for (final path in game.motions)
                    TweenAnimationBuilder<double>(
                      key: ValueKey('${game.moves}:${path.from}:${path.to}'),
                      duration: const Duration(milliseconds: 150),
                      tween: Tween(begin: 0, end: 1),
                      builder: (context, t, _) =>
                          tileAt(path, t, cell, gap, color(path.value)),
                    )
                else
                  for (var i = 0; i < game.board.length; i++)
                    if (game.board[i] != 0) tile(i, game.board[i]),
              ],
            ),
          );
        },
      ),
    ),
  );
  Widget tileAt(
    TileMotion path,
    double t,
    double cell,
    double gap,
    Color color,
  ) => Positioned(
    left:
        gap +
        ((path.from % game.size) * (1 - t) + (path.to % game.size) * t) *
            (cell + gap),
    top:
        gap +
        ((path.from ~/ game.size) * (1 - t) + (path.to ~/ game.size) * t) *
            (cell + gap),
    width: cell,
    height: cell,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: FittedBox(
          child: Text(
            '${path.value}',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: Color(0xff162e35),
            ),
          ),
        ),
      ),
    ),
  );
}

class Confetti extends StatelessWidget {
  const Confetti({super.key});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(seconds: 2),
    builder: (context, t, _) => CustomPaint(painter: ConfettiPainter(t)),
  );
}

class ConfettiPainter extends CustomPainter {
  ConfettiPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(2048);
    for (var i = 0; i < 60; i++) {
      final x = rng.nextDouble() * size.width;
      final y =
          (rng.nextDouble() * size.height + t * size.height) % size.height;
      canvas.drawCircle(
        Offset(x, y),
        3,
        Paint()
          ..color = [
            Colors.tealAccent,
            Colors.amber,
            Colors.pinkAccent,
          ][i % 3].withValues(alpha: 1 - t),
      );
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) => oldDelegate.t != t;
}

class Stats extends StatelessWidget {
  const Stats({super.key, required this.controller});
  final AppController controller;
  @override
  Widget build(BuildContext context) => Shell(
    title: 'YOUR JOURNEY',
    children: [
      for (final item in {
        'Total moves': controller.stats['moves'] ?? 0,
        'Games completed': controller.stats['completed'] ?? 0,
        'Largest tile': controller.stats['largest'] ?? 0,
      }.entries)
        ListTile(title: Text(item.key), trailing: Text('${item.value}')),
      const Divider(),
      const Text('LOCAL ACHIEVEMENTS', style: TextStyle(letterSpacing: 2)),
      for (final goal in [128, 512, 2048, 4096])
        ListTile(
          leading: Icon(
            (controller.stats['largest'] ?? 0) >= goal
                ? Icons.emoji_events
                : Icons.lock_outline,
          ),
          title: Text('Reach $goal'),
          subtitle: Text(
            (controller.stats['largest'] ?? 0) >= goal
                ? 'Unlocked'
                : 'Keep merging',
          ),
        ),
      for (final mode in AppController.modes.keys)
        ListTile(
          title: Text('${mode.toUpperCase()} best'),
          trailing: Text('${controller.stats['best.$mode'] ?? 0}'),
        ),
    ],
  );
}

class Settings extends StatelessWidget {
  const Settings({super.key, required this.controller});
  final AppController controller;
  @override
  Widget build(BuildContext context) => Shell(
    title: 'YOUR SPACE',
    children: [
      DropdownButtonFormField<String>(
        initialValue: controller.theme,
        decoration: const InputDecoration(labelText: 'Appearance'),
        items: [
          for (final theme in ['light', 'dark', 'amoled'])
            DropdownMenuItem(value: theme, child: Text(theme.toUpperCase())),
        ],
        onChanged: (v) => controller.setOption('theme', v),
      ),
      SwitchListTile(
        title: const Text('Sound effects'),
        value: controller.sound,
        onChanged: (v) => controller.setOption('sound', v),
      ),
      SwitchListTile(
        title: const Text('Haptic feedback'),
        value: controller.haptics,
        onChanged: (v) => controller.setOption('haptics', v),
      ),
      if (AuthScope.of(context) != null)
        ListTile(
          title: const Text('Your account'),
          onTap: () => open(
            context,
            AccountScreen(
              auth: AuthScope.of(context)!,
              clearLocal: controller.store.clearAccount,
            ),
          ),
        ),
      ListTile(
        title: const Text('Privacy & terms'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => open(context, const Legal()),
      ),
      if (controller.purchases != null)
        ListTile(
          title: const Text('Remove ads'),
          onTap: () =>
              open(context, PurchaseScreen(purchases: controller.purchases!)),
        ),
      if (controller.ads != null)
        ListTile(
          title: const Text('Advertising privacy options'),
          onTap: controller.ads!.privacyOptions,
        ),
      const AboutListTile(
        applicationName: 'Lumen Tiles · 2048',
        applicationVersion: '1.0.0',
        applicationLegalese:
            'Original Lumen visual design. Apache-2.0 source licence.',
      ),
    ],
  );
}

class Help extends StatelessWidget {
  const Help({super.key});
  @override
  Widget build(BuildContext context) => const Shell(
    title: 'HOW TO PLAY',
    children: [
      Text(
        'One swipe. More possibilities.',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      ),
      SizedBox(height: 24),
      Text(
        'Swipe in any direction to slide every tile. Matching neighbours merge once per move: 2 + 2 becomes 4. Each successful move adds a new 2 or 4. Merged values add to your score.\n\nReach 2048, then continue as far as you like. The game ends when the board is full with no adjacent matches.\n\nYou have three undos per game. Restart asks before clearing your board. Every mode saves separately. Daily challenges use the same UTC seed and can be retried.\n\nTip: keep your largest tile near one corner. Use the arrow buttons if swiping is difficult.',
      ),
    ],
  );
}

class Legal extends StatelessWidget {
  const Legal({super.key});
  @override
  Widget build(BuildContext context) => Shell(
    title: 'PRIVACY & TERMS',
    children: [
      ListTile(
        title: const Text('Privacy Policy'),
        onTap: () => openLegal(context, LegalDocument.privacy),
      ),
      ListTile(
        title: const Text('Terms & Conditions'),
        onTap: () => openLegal(context, LegalDocument.terms),
      ),
      ListTile(
        title: const Text('Data Deletion Instructions'),
        onTap: () => openLegal(context, LegalDocument.deletion),
      ),
    ],
  );
}

class AuthScope extends InheritedWidget {
  const AuthScope({super.key, required this.auth, required super.child});
  final GameAuth? auth;
  static GameAuth? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthScope>()?.auth;
  @override
  bool updateShouldNotify(AuthScope old) => old.auth != auth;
}

class AdaptiveBanner extends StatefulWidget {
  const AdaptiveBanner({super.key, required this.ads});
  final Ads ads;
  @override
  State<AdaptiveBanner> createState() => _AdaptiveBannerState();
}

class _AdaptiveBannerState extends State<AdaptiveBanner> {
  BannerAd? banner;
  int width = 0;
  bool loaded = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    load();
  }

  Future<void> load() async {
    final next = MediaQuery.sizeOf(context).width.clamp(0, 512).toInt() - 48;
    if (next == width || next <= 0) return;
    width = next;
    banner?.dispose();
    banner = null;
    loaded = false;
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(next);
    if (!mounted || size == null || !widget.ads.allowed || widget.ads.removed) {
      return;
    }
    final ad = BannerAd(
      adUnitId: AdIds.banner,
      size: size,
      request: const AdRequest(nonPersonalizedAds: true),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted && identical(ad, banner)) {
            setState(() => loaded = true);
          } else {
            ad.dispose();
          }
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (mounted) setState(() => loaded = false);
        },
      ),
    );
    banner = ad;
    await ad.load();
  }

  @override
  void dispose() {
    banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => !loaded || banner == null
      ? const SizedBox.shrink()
      : Column(
          children: [
            const Text('ADVERTISEMENT', style: TextStyle(fontSize: 10)),
            SizedBox(
              width: banner!.size.width.toDouble(),
              height: banner!.size.height.toDouble(),
              child: AdWidget(ad: banner!),
            ),
          ],
        );
}

class PurchaseScreen extends StatelessWidget {
  const PurchaseScreen({super.key, required this.purchases});
  final Purchases purchases;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: purchases,
    builder: (context, _) => Shell(
      title: 'A QUIETER SPACE',
      children: [
        const Icon(Icons.spa_outlined, size: 64),
        const SizedBox(height: 24),
        const Text(
          'Keep your focus.',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        const Text(
          'One-time purchase removes banner and interstitial ads. Reward videos remain optional. No subscription.',
        ),
        const SizedBox(height: 24),
        Text(purchases.message),
        FilledButton(
          onPressed: purchases.canBuy ? purchases.buy : null,
          child: Text(
            purchases.pending
                ? 'Waiting for store…'
                : purchases.removed
                ? 'Ads removed'
                : purchases.product == null
                ? 'Currently unavailable'
                : 'Remove ads · ${purchases.product!.price}',
          ),
        ),
        TextButton(
          onPressed: purchases.pending ? null : purchases.restore,
          child: const Text('Restore purchases'),
        ),
      ],
    ),
  );
}
