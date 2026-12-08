import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'menu.dart';
import 'scores.dart';
import 'sound.dart';

/// Tests switch this off because they cannot download fonts.
bool kUseGoogleFonts = true;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  Sfx.instance.init();
  runApp(const BlockPuzzleApp());
}

class BlockPuzzleApp extends StatelessWidget {
  const BlockPuzzleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gem Blast',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Palette.bgDeep,
      ),
      home: const SplashScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// Look & feel
// ---------------------------------------------------------------------------

class Palette {
  static const bgTop = Color(0xFF1B1F4B);
  static const bgMid = Color(0xFF0F1230);
  static const bgDeep = Color(0xFF070918);
  static const text = Color(0xFFF2F4FF);
  static const muted = Color(0xFF9AA3D1);
  static const glass = Color(0x12FFFFFF);
  static const glassBorder = Color(0x1CFFFFFF);
  static const cyan = Color(0xFF5CF2E0);
  static const violet = Color(0xFF8B6CFF);
  static const ink = Color(0xFF0B0E26);

  static const accent = LinearGradient(
    colors: [cyan, violet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Jewel colours: ruby, amber, citrine, emerald, sapphire, amethyst, rose.
  static const blocks = [
    // Bright and saturated for contrast on the dark board; depth comes from a dark
    // drop shadow rather than a coloured glow, so they stand out without glare.
    Color(0xFFFF5470),
    Color(0xFFFF9F43),
    Color(0xFFFFD43B),
    Color(0xFF2ED39A),
    Color(0xFF4D8DFF),
    Color(0xFFA06BFF),
    Color(0xFFFF6FB5),
  ];
}

TextStyle font({
  double size = 14,
  FontWeight weight = FontWeight.w600,
  Color color = Palette.text,
  double? height,
  double? spacing,
  List<Shadow>? shadows,
}) {
  final base = TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: spacing,
    shadows: shadows,
  );
  return kUseGoogleFonts ? GoogleFonts.sora(textStyle: base) : base;
}

/// Night-sky gradient with faint stars and two colour blooms.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Palette.bgTop, Palette.bgMid, Palette.bgDeep],
          stops: [0, 0.5, 1],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(top: -140, right: -90, child: _Bloom(color: Color(0x3A8B6CFF), size: 360)),
          const Positioned(bottom: -160, left: -110, child: _Bloom(color: Color(0x2A5CF2E0), size: 400)),
          const Positioned.fill(child: CustomPaint(painter: _StarsPainter())),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Bloom extends StatelessWidget {
  const _Bloom({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  const _StarsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(7); // fixed seed: same sky every frame
    final paint = Paint();
    for (var i = 0; i < 70; i++) {
      paint.color = Colors.white.withValues(alpha: 0.08 + rng.nextDouble() * 0.25);
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        0.6 + rng.nextDouble() * 1.1,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.radius = 16, this.padding});
  final Widget child;
  final double radius;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Palette.glass,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Palette.glassBorder),
      ),
      child: child,
    );
  }
}

class PrimaryButton extends StatefulWidget {
  const PrimaryButton({super.key, required this.label, required this.onTap, this.icon, this.big = false});
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool big;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.95 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: widget.big ? 48 : 22, vertical: widget.big ? 18 : 13),
          decoration: BoxDecoration(
            gradient: Palette.accent,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(color: Palette.violet.withValues(alpha: 0.5), blurRadius: 26, offset: const Offset(0, 8)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: Palette.ink, size: widget.big ? 26 : 20),
                const SizedBox(width: 8),
              ],
              Text(widget.label, style: font(size: widget.big ? 21 : 15, weight: FontWeight.w800, color: Palette.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

class GlassIconButton extends StatelessWidget {
  const GlassIconButton({super.key, required this.icon, required this.onTap, this.tooltip});
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Palette.glass,
              border: Border.all(color: Palette.glassBorder),
            ),
            child: Icon(icon, color: Palette.text, size: 22),
          ),
        ),
      ),
    );
  }
}

class SoundButton extends StatelessWidget {
  const SoundButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: Sfx.instance.enabled,
      builder: (context, on, _) => GlassIconButton(
        icon: on ? Icons.volume_up_rounded : Icons.volume_off_rounded,
        tooltip: on ? 'Sound on' : 'Sound off',
        onTap: Sfx.instance.toggle,
      ),
    );
  }
}

/// A glossy jewel-like block.
class Block extends StatelessWidget {
  const Block({super.key, required this.color, this.glow = true, this.opacity = 1});

  final Color color;
  final bool glow;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final s = box.maxWidth;
      final r = s * 0.22;
      return Opacity(
        opacity: opacity,
        child: Container(
          margin: EdgeInsets.all(s * 0.05),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color.lerp(color, Colors.white, 0.24)!, color, Color.lerp(color, Colors.black, 0.18)!],
              stops: const [0, 0.55, 1],
            ),
            // A soft dark drop shadow instead of a coloured glow: gives depth without glare.
            boxShadow: glow
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: s * 0.12, offset: Offset(0, s * 0.06))]
                : null,
          ),
          child: Stack(
            children: [
              // Shine in the top-left corner.
              Positioned(
                left: s * 0.12,
                top: s * 0.1,
                width: s * 0.42,
                height: s * 0.16,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(s),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Home
// ---------------------------------------------------------------------------

/// A little tetromino arrangement whose blocks pop in one by one.
class Logo extends StatelessWidget {
  const Logo({super.key});

  static const _cells = [
    (0, 0, 4), (0, 1, 4), (1, 0, 4), //
    (0, 2, 2), (1, 2, 2), (2, 2, 2),
    (1, 1, 0), (2, 0, 3), (2, 1, 3),
  ];

  @override
  Widget build(BuildContext context) {
    const cell = 44.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1300),
      builder: (context, t, _) => Transform.rotate(
        angle: -0.08,
        child: SizedBox(
          width: cell * 3,
          height: cell * 3,
          child: Stack(
            children: [
              for (var i = 0; i < _cells.length; i++)
                Builder(builder: (context) {
                  final (r, c, color) = _cells[i];
                  final local = ((t - i * 0.07) / 0.4).clamp(0.0, 1.0);
                  return Positioned(
                    left: c * cell,
                    top: r * cell,
                    width: cell,
                    height: cell,
                    child: Transform.scale(
                      scale: Curves.easeOutBack.transform(local),
                      child: Block(color: Palette.blocks[color]),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Game
// ---------------------------------------------------------------------------

/// Shapes drawn as text: '#' is a block, '.' is empty.
const List<List<String>> kShapes = [
  ['#'],
  ['##'], ['#', '#'],
  ['###'], ['#', '#', '#'],
  ['####'], ['#', '#', '#', '#'],
  ['#####'], ['#', '#', '#', '#', '#'],
  ['##', '##'],
  ['###', '###', '###'],
  ['#.', '##'], ['.#', '##'], ['##', '#.'], ['##', '.#'],
  ['#..', '#..', '###'], ['..#', '..#', '###'], ['###', '#..', '#..'], ['###', '..#', '..#'],
  ['###', '.#.'], ['.#.', '###'], ['#.', '##', '#.'], ['.#', '##', '.#'],
  ['##.', '.##'], ['.##', '##.'], ['#.', '##', '.#'], ['.#', '##', '#.'],
  ['#.', '#.', '##'], ['.#', '.#', '##'], ['##', '#.', '#.'], ['##', '.#', '.#'],
  ['###', '#..'], ['###', '..#'], ['#..', '###'], ['..#', '###'],
];

class Piece {
  Piece(List<String> rows, this.colorIndex, [this.shapeIndex = 0])
      : cells = [
          for (var r = 0; r < rows.length; r++)
            for (var c = 0; c < rows[r].length; c++)
              if (rows[r][c] == '#') (r, c)
        ],
        h = rows.length,
        w = rows.map((s) => s.length).reduce(max);

  final List<(int, int)> cells;
  final int colorIndex;

  /// Index into kShapes, so a saved tray can be rebuilt.
  final int shapeIndex;
  final int w;
  final int h;

  Color get color => Palette.blocks[colorIndex];
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int n = 8;
  static const double boardPad = 8;

  final Random _rng = Random();
  final Sfx _sfx = Sfx.instance;
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _boardKey = GlobalKey();

  /// Colour index of each board cell, or null when empty.
  List<int?> _board = List.filled(n * n, null);
  List<Piece?> _tray = [null, null, null];
  int _dealTick = 0;

  int _score = 0;
  int _best = 0;
  int _bestAtStart = 0;
  int _streak = 0;
  bool _over = false;
  bool _busy = false;

  // Lines being cleared (animated out) and the sparks they leave.
  Set<int> _clearing = {};
  int _clearTick = 0;
  List<(int, Color)> _sparks = [];

  // Floating score text.
  String _toast = '';
  String _toastSub = '';
  int _toastTick = 0;

  // Drag state.
  int? _dragIndex;
  Offset _dragTopLeft = Offset.zero; // in stack coordinates
  (int, int)? _hover; // board row/col where the piece would land
  bool _overBoard = false;

  double _stride = 40; // size of one board cell, set during build

  @override
  void initState() {
    super.initState();
    _loadBest();
    _restoreOrNew();
  }

  // ---- Saved game: closing the app keeps the board and tray ----

  static const _saveKey = 'game';

  /// Saves score, combo, board and tray. [clearing] cells are saved as empty,
  /// since they are about to disappear. A finished game is not kept.
  Future<void> _saveGame({Set<int> clearing = const {}}) async {
    final prefs = await SharedPreferences.getInstance();
    if (_over) {
      await prefs.remove(_saveKey);
      return;
    }
    final board = [
      for (var i = 0; i < n * n; i++)
        _board[i] == null || clearing.contains(i) ? '-' : '${_board[i]}',
    ].join();
    final tray = [for (final p in _tray) p == null ? '-' : '${p.shapeIndex}:${p.colorIndex}'].join(',');
    await prefs.setString(_saveKey, '$_score|$_streak|$board|$tray');
  }

  /// Continues the saved game if there is one, otherwise deals a new game.
  Future<void> _restoreOrNew() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_saveKey);
    if (!mounted) return;
    try {
      if (raw == null) throw const FormatException('no save');
      final parts = raw.split('|');
      final board = parts[2];
      if (board.length != n * n) throw const FormatException('bad board');
      final tray = [
        for (final t in parts[3].split(','))
          t == '-'
              ? null
              : Piece(
                  kShapes[int.parse(t.split(':')[0])],
                  int.parse(t.split(':')[1]),
                  int.parse(t.split(':')[0]),
                ),
      ];
      if (tray.length != 3 || tray.every((p) => p == null)) throw const FormatException('bad tray');
      setState(() {
        _score = int.parse(parts[0]);
        _streak = int.parse(parts[1]);
        _board = [for (var i = 0; i < n * n; i++) board[i] == '-' ? null : int.parse(board[i])];
        _tray = tray;
        _dealTick++;
        _over = !_tray.whereType<Piece>().any(_fitsAnywhere);
      });
    } catch (_) {
      _newGame(silent: true);
    }
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _best = prefs.getInt('best') ?? 0;
      _bestAtStart = _best;
    });
  }

  Future<void> _saveBest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('best', _best);
  }

  @override
  void dispose() {
    _record();
    super.dispose();
  }

  bool _recorded = false;

  /// Saves the current game to the high-score list once.
  void _record() {
    if (_recorded || _score <= 0) return;
    _recorded = true;
    ScoreBook.add(_score);
  }

  void _newGame({bool silent = false}) {
    if (!silent) _sfx.play('deal');
    _record();
    setState(() {
      _recorded = false;
      _board = List.filled(n * n, null);
      _score = 0;
      _bestAtStart = _best;
      _streak = 0;
      _over = false;
      _busy = false;
      _clearing = {};
      _sparks = [];
      _refill();
    });
    _saveGame();
  }

  Piece _randomPiece() {
    final shape = _rng.nextInt(kShapes.length);
    return Piece(kShapes[shape], _rng.nextInt(Palette.blocks.length), shape);
  }

  /// Deals three new pieces, preferring a set where at least one fits.
  void _refill() {
    _dealTick++;
    for (var attempt = 0; attempt < 20; attempt++) {
      final set = [_randomPiece(), _randomPiece(), _randomPiece()];
      if (set.any(_fitsAnywhere) || attempt == 19) {
        // Copy into a nullable list: slots become null once a piece is used.
        _tray = List<Piece?>.of(set);
        return;
      }
    }
  }

  bool _fits(Piece p, int row, int col) {
    for (final (r, c) in p.cells) {
      final rr = row + r, cc = col + c;
      if (rr < 0 || cc < 0 || rr >= n || cc >= n) return false;
      if (_board[rr * n + cc] != null) return false;
    }
    return true;
  }

  bool _fitsAnywhere(Piece p) {
    for (var r = 0; r <= n - p.h; r++) {
      for (var c = 0; c <= n - p.w; c++) {
        if (_fits(p, r, c)) return true;
      }
    }
    return false;
  }

  /// Cells of every full row/column if [extra] were also filled, and the line count.
  (Set<int>, int) _fullLines([Set<int> extra = const {}]) {
    bool filled(int i) => _board[i] != null || extra.contains(i);
    final out = <int>{};
    var lines = 0;
    for (var r = 0; r < n; r++) {
      final cells = List.generate(n, (c) => r * n + c);
      if (cells.every(filled)) {
        out.addAll(cells);
        lines++;
      }
    }
    for (var c = 0; c < n; c++) {
      final cells = List.generate(n, (r) => r * n + c);
      if (cells.every(filled)) {
        out.addAll(cells);
        lines++;
      }
    }
    return (out, lines);
  }

  void _place(int trayIndex, int row, int col) {
    final p = _tray[trayIndex]!;
    for (final (r, c) in p.cells) {
      _board[(row + r) * n + (col + c)] = p.colorIndex;
    }
    _tray[trayIndex] = null;
    var gained = p.cells.length;

    final (toClear, lines) = _fullLines();
    if (lines > 0) {
      _streak++;
      final lineScore = 10 * lines * lines;
      final comboBonus = _streak > 1 ? 10 * (_streak - 1) : 0;
      gained += lineScore + comboBonus;
      _toast = switch (lines) { 1 => 'Nice!', 2 => 'Great!', 3 => 'Amazing!', _ => 'Unreal!' };
      _toastSub = '+${lineScore + comboBonus}${_streak > 1 ? '  ·  Combo x$_streak' : ''}';
      _toastTick++;
      final big = lines >= 2 || _streak > 1;
      _sfx.play(big ? 'combo' : 'clear');
      _sfx.haptic(big ? HapticKind.heavy : HapticKind.medium);
    } else {
      _streak = 0;
      _sfx.play('place', volume: 0.8);
      _sfx.haptic(HapticKind.light);
    }

    _score += gained;
    if (_score > _best) {
      _best = _score;
      _saveBest();
    }

    if (_tray.every((t) => t == null)) {
      _refill();
      Future.delayed(const Duration(milliseconds: 120), () => _sfx.play('deal', volume: 0.6));
    }

    if (toClear.isEmpty) {
      _checkOver();
      _saveGame();
      return;
    }
    _saveGame(clearing: toClear);

    _clearing = toClear;
    _sparks = [for (final i in toClear) (i, Palette.blocks[_board[i]!])];
    _clearTick++;
    _busy = true;
    Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        for (final i in _clearing) {
          _board[i] = null;
        }
        _clearing = {};
        _busy = false;
        _checkOver();
      });
      _saveGame(); // drops the save if that clear ended the game
    });
  }

  void _checkOver() {
    _over = !_tray.whereType<Piece>().any(_fitsAnywhere);
    if (_over) {
      _record();
      Future.delayed(const Duration(milliseconds: 250), () {
        _sfx.play('over');
        _sfx.haptic(HapticKind.heavy);
      });
    }
  }

  // ---------- Dragging ----------

  Offset _toStack(Offset global) {
    final box = _stackKey.currentContext!.findRenderObject() as RenderBox;
    return box.globalToLocal(global);
  }

  void _dragStart(int index, Offset global) {
    if (_busy || _over || _tray[index] == null) return;
    _sfx.play('pick', volume: 0.7);
    _sfx.haptic(HapticKind.select);
    setState(() => _dragIndex = index);
    _dragUpdate(global);
  }

  void _dragUpdate(Offset global) {
    final i = _dragIndex;
    if (i == null) return;
    final p = _tray[i]!;
    final finger = _toStack(global);
    final pw = p.w * _stride, ph = p.h * _stride;
    // Lift the piece above the finger so it stays visible.
    final topLeft = finger + Offset(-pw / 2, -ph - _stride * 0.9);

    final boardBox = _boardKey.currentContext!.findRenderObject() as RenderBox;
    final boardTopLeft = _toStack(boardBox.localToGlobal(Offset.zero));
    final gridOrigin = boardTopLeft + const Offset(boardPad, boardPad);
    final col = ((topLeft.dx - gridOrigin.dx) / _stride).round();
    final row = ((topLeft.dy - gridOrigin.dy) / _stride).round();
    final centre = topLeft + Offset(pw / 2, ph / 2);
    final boardRect = boardTopLeft & boardBox.size;

    setState(() {
      _dragTopLeft = topLeft;
      _hover = _fits(p, row, col) ? (row, col) : null;
      _overBoard = boardRect.contains(centre);
    });
  }

  void _dragEnd() {
    final i = _dragIndex;
    if (i == null) return;
    final h = _hover;
    if (h == null && _overBoard) {
      _sfx.play('invalid', volume: 0.6);
      _sfx.haptic(HapticKind.light);
    }
    setState(() {
      if (h != null) _place(i, h.$1, h.$2);
      _dragIndex = null;
      _hover = null;
      _overBoard = false;
    });
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: LayoutBuilder(builder: (context, box) {
            final boardSize = [box.maxWidth - 32, 440.0, box.maxHeight - 330].reduce(min).clamp(240.0, 440.0);
            _stride = (boardSize - boardPad * 2) / n;

            return Stack(
              key: _stackKey,
              children: [
                Center(
                  child: SizedBox(
                    width: boardSize,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _topBar(),
                        const SizedBox(height: 16),
                        _scores(),
                        const SizedBox(height: 16),
                        _boardView(boardSize),
                        const SizedBox(height: 18),
                        _trayView(),
                      ],
                    ),
                  ),
                ),
                if (_dragIndex != null)
                  Positioned(
                    left: _dragTopLeft.dx,
                    top: _dragTopLeft.dy,
                    child: IgnorePointer(
                      child: Transform.scale(
                        scale: 1.04,
                        child: PieceView(piece: _tray[_dragIndex!]!, cell: _stride),
                      ),
                    ),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Row(
      children: [
        GlassIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Home',
          onTap: () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: Center(
            child: ShaderMask(
              shaderCallback: (r) => Palette.accent.createShader(r),
              child: Text('Gem Blast', style: font(size: 22, weight: FontWeight.w800, color: Colors.white)),
            ),
          ),
        ),
        GlassIconButton(icon: Icons.refresh_rounded, tooltip: 'New game', onTap: _newGame),
        const SizedBox(width: 8),
        const SoundButton(),
      ],
    );
  }

  Widget _scores() {
    return Row(
      children: [
        Expanded(child: _scorePill('SCORE', _score)),
        const SizedBox(width: 12),
        Expanded(child: _scorePill('BEST', _best, icon: Icons.emoji_events_rounded)),
      ],
    );
  }

  Widget _scorePill(String label, int value, {IconData? icon}) {
    return Glass(
      radius: 18,
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: const Color(0xFFFFD23F)),
                const SizedBox(width: 4),
              ],
              Text(label, style: font(size: 11, color: Palette.muted, spacing: 2)),
            ],
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: value.toDouble()),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            builder: (context, v, _) => Text('${v.round()}', style: font(size: 24, weight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _boardView(double boardSize) {
    // Preview of where the dragged piece will land.
    final ghost = <int>{};
    var ghostColor = Colors.white;
    var willClear = <int>{};
    final h = _hover;
    if (_dragIndex != null && h != null) {
      final p = _tray[_dragIndex!]!;
      ghostColor = p.color;
      for (final (r, c) in p.cells) {
        ghost.add((h.$1 + r) * n + (h.$2 + c));
      }
      willClear = _fullLines(ghost).$1;
    }

    Positioned at(int i, Widget child, {Key? key}) => Positioned(
          key: key,
          left: (i % n) * _stride,
          top: (i ~/ n) * _stride,
          width: _stride,
          height: _stride,
          child: child,
        );

    return Container(
      key: _boardKey,
      width: boardSize,
      height: boardSize,
      padding: const EdgeInsets.all(boardPad),
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Palette.glassBorder),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 40, offset: const Offset(0, 18)),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Empty slots are always drawn underneath; blocks sit on top.
          for (var i = 0; i < n * n; i++)
            at(
              i,
              Container(
                margin: EdgeInsets.all(_stride * 0.05),
                decoration: BoxDecoration(
                  color: willClear.contains(i) ? ghostColor.withValues(alpha: 0.18) : const Color(0x0DFFFFFF),
                  borderRadius: BorderRadius.circular(_stride * 0.22),
                  border: Border.all(color: const Color(0x0AFFFFFF)),
                ),
              ),
            ),
          for (var i = 0; i < n * n; i++)
            if (_board[i] != null || ghost.contains(i)) at(i, _cell(i, ghost, ghostColor, willClear), key: ValueKey('cell$i')),
          if (_sparks.isNotEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: Sparks(key: ValueKey(_clearTick), cells: _sparks, stride: _stride, columns: n),
              ),
            ),
          if (_toastTick > 0) _toastView(),
          if (_over) _gameOver(),
        ],
      ),
    );
  }

  Widget _cell(int i, Set<int> ghost, Color ghostColor, Set<int> willClear) {
    final value = _board[i];

    if (_clearing.contains(i) && value != null) {
      return TweenAnimationBuilder<double>(
        key: ValueKey('clear$_clearTick-$i'),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeIn,
        builder: (context, t, child) => Opacity(
          opacity: (1 - t).clamp(0.0, 1.0),
          child: Transform.scale(scale: 1 + 0.25 * t, child: child),
        ),
        child: const Block(color: Colors.white),
      );
    }

    if (value != null) {
      // Blocks in a line the dragged piece would complete take on its colour.
      return Block(color: willClear.contains(i) ? ghostColor : Palette.blocks[value]);
    }
    return Block(color: ghostColor, glow: false, opacity: willClear.contains(i) ? 0.95 : 0.4);
  }

  Widget _toastView() {
    return Positioned.fill(
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          key: ValueKey(_toastTick),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1200),
          builder: (context, v, _) {
            final opacity = v < 0.12 ? v / 0.12 : (1 - v) / 0.88;
            final pop = Curves.easeOutBack.transform((v / 0.25).clamp(0.0, 1.0));
            return Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, -26 * v),
                child: Transform.scale(
                  scale: 0.6 + 0.4 * pop,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ShaderMask(
                          shaderCallback: (r) => const LinearGradient(
                            colors: [Colors.white, Color(0xFFFFE08A)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ).createShader(r),
                          child: Text(
                            _toast,
                            style: font(
                              size: 40,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              shadows: const [Shadow(color: Color(0xAA000000), blurRadius: 16)],
                            ),
                          ),
                        ),
                        Text(
                          _toastSub,
                          style: font(
                            size: 16,
                            weight: FontWeight.w700,
                            color: Palette.cyan,
                            shadows: const [Shadow(color: Color(0xAA000000), blurRadius: 10)],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _trayView() {
    final trayCell = _stride * 0.52;
    return Glass(
      radius: 22,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SizedBox(
        height: trayCell * 5 + 6,
        child: Row(
          children: [
            for (var i = 0; i < 3; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (d) => _dragStart(i, d.globalPosition),
                  onPanUpdate: (d) => _dragUpdate(d.globalPosition),
                  onPanEnd: (_) => _dragEnd(),
                  onPanCancel: _dragEnd,
                  child: Center(child: _trayPiece(i, trayCell)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _trayPiece(int i, double cell) {
    final p = _tray[i];
    if (p == null || _dragIndex == i) return const SizedBox.shrink();
    final usable = _fitsAnywhere(p);
    return TweenAnimationBuilder<double>(
      key: ValueKey('deal$_dealTick-$i'),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + i * 90),
      curve: Curves.easeOutBack,
      builder: (context, v, child) => Transform.translate(
        offset: Offset(0, 30 * (1 - v)),
        child: Transform.scale(scale: v.clamp(0.0, 1.2), child: child),
      ),
      child: AnimatedOpacity(
        opacity: usable ? 1 : 0.25,
        duration: const Duration(milliseconds: 200),
        child: PieceView(piece: p, cell: cell),
      ),
    );
  }

  Widget _gameOver() {
    final newBest = _score > _bestAtStart && _score > 0;
    return Positioned.fill(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (context, v, child) => BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8 * v, sigmaY: 8 * v),
            child: Opacity(opacity: v, child: Transform.scale(scale: 0.94 + 0.06 * v, child: child)),
          ),
          child: Container(
            color: Palette.bgDeep.withValues(alpha: 0.6),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.grid_view_rounded, color: Palette.muted, size: 40),
                const SizedBox(height: 10),
                Text('No space left', style: font(size: 28, weight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('Score $_score', style: font(size: 17, weight: FontWeight.w500, color: Palette.muted)),
                if (newBest) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(gradient: Palette.accent, borderRadius: BorderRadius.circular(20)),
                    child: Text('NEW BEST', style: font(size: 11, weight: FontWeight.w800, color: Palette.ink, spacing: 1.5)),
                  ),
                ],
                const SizedBox(height: 22),
                PrimaryButton(label: 'Play again', icon: Icons.refresh_rounded, onTap: _newGame),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PieceView extends StatelessWidget {
  const PieceView({super.key, required this.piece, required this.cell});

  final Piece piece;
  final double cell;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: piece.w * cell,
      height: piece.h * cell,
      child: Stack(
        children: [
          for (final (r, c) in piece.cells)
            Positioned(
              left: c * cell,
              top: r * cell,
              width: cell,
              height: cell,
              child: Block(color: piece.color),
            ),
        ],
      ),
    );
  }
}

/// Little coloured shards that fly out of cleared cells.
class Sparks extends StatefulWidget {
  const Sparks({super.key, required this.cells, required this.stride, required this.columns});

  final List<(int, Color)> cells;
  final double stride;
  final int columns;

  @override
  State<Sparks> createState() => _SparksState();
}

class _Spark {
  _Spark(this.pos, this.vel, this.color, this.size, this.spin);
  final Offset pos;
  final Offset vel;
  final Color color;
  final double size;
  final double spin;
}

class _SparksState extends State<Sparks> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  late final List<_Spark> _sparks;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    final s = widget.stride;
    _sparks = [
      for (final (i, color) in widget.cells)
        for (var k = 0; k < 3; k++)
          _Spark(
            Offset((i % widget.columns + 0.5) * s, (i ~/ widget.columns + 0.5) * s),
            Offset((rng.nextDouble() - 0.5) * s * 5, -rng.nextDouble() * s * 4 - s),
            color,
            s * (0.12 + rng.nextDouble() * 0.14),
            (rng.nextDouble() - 0.5) * 10,
          ),
    ];
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => CustomPaint(painter: _SparksPainter(_sparks, _c.value, widget.stride)),
    );
  }
}

class _SparksPainter extends CustomPainter {
  _SparksPainter(this.sparks, this.t, this.stride);
  final List<_Spark> sparks;
  final double t;
  final double stride;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final paint = Paint();
    final gravity = stride * 9;
    for (final s in sparks) {
      final p = s.pos + s.vel * t + Offset(0, 0.5 * gravity * t * t);
      paint.color = s.color.withValues(alpha: (1 - t).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(s.spin * t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: s.size, height: s.size),
          Radius.circular(s.size * 0.25),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SparksPainter old) => old.t != t;
}
