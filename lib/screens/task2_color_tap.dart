import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ──────────────────────────────────────────────────────────────────────────────
// TASK 2 – Mini Interactive Screen: Color Tap
// Age: 3–5 years
// Tap shapes to fill them with colors → chime animation plays.
// When all shapes are colored → confetti celebration!
// ──────────────────────────────────────────────────────────────────────────────

class Task2ColorTap extends StatefulWidget {
  const Task2ColorTap({super.key});

  @override
  State<Task2ColorTap> createState() => _Task2ColorTapState();
}

class _Task2ColorTapState extends State<Task2ColorTap>
    with TickerProviderStateMixin {
  final List<Color> _palette = [
    const Color(0xFF8ECAE6),
    const Color(0xFFA8D5B5),
    const Color(0xFFFFCBA4),
    const Color(0xFFF8BBD0),
    const Color(0xFFD0B4E8),
    const Color(0xFFFFD166),
    const Color(0xFFFF6B9D),
    const Color(0xFF6BCFB5),
  ];

  late List<_ColorShape> _shapes;
  int _selectedColorIndex = 0;
  bool _allColored = false;
  late AnimationController _celebrationCtrl;
  late AnimationController _pulseCtrl;
  final List<_Sparkle> _sparkles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _shapes = _buildShapes();

    _celebrationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  List<_ColorShape> _buildShapes() {
    return [
      _ColorShape(id: 0, type: ShapeType.star,    label: '⭐ Star',    x: 0.15, y: 0.18, size: 90),
      _ColorShape(id: 1, type: ShapeType.circle,  label: '🔵 Circle',  x: 0.60, y: 0.14, size: 85),
      _ColorShape(id: 2, type: ShapeType.heart,   label: '❤️ Heart',   x: 0.38, y: 0.35, size: 95),
      _ColorShape(id: 3, type: ShapeType.square,  label: '🟩 Square',  x: 0.10, y: 0.52, size: 80),
      _ColorShape(id: 4, type: ShapeType.triangle,label: '🔺 Triangle',x: 0.68, y: 0.48, size: 88),
      _ColorShape(id: 5, type: ShapeType.diamond, label: '💎 Diamond', x: 0.22, y: 0.70, size: 82),
      _ColorShape(id: 6, type: ShapeType.circle,  label: '🌸 Flower',  x: 0.62, y: 0.70, size: 78),
      _ColorShape(id: 7, type: ShapeType.star,    label: '🌟 Star',    x: 0.42, y: 0.58, size: 70),
    ];
  }

  void _tapShape(int id) {
    HapticFeedback.lightImpact();
    final shape = _shapes.firstWhere((s) => s.id == id);
    if (shape.isColored) return;

    final color = _palette[_selectedColorIndex];
    setState(() {
      shape.fillColor = color;
      shape.isColored = true;
    });

    // Sparkle effect
    final pos = Offset(
      MediaQuery.of(context).size.width * shape.x,
      MediaQuery.of(context).size.height * shape.y,
    );
    _addSparkles(pos, color);

    // Check if all done
    if (_shapes.every((s) => s.isColored)) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          setState(() => _allColored = true);
          _celebrationCtrl.forward();
        }
      });
    }
  }

  void _addSparkles(Offset center, Color color) {
    final newSparkles = List.generate(8, (i) {
      final angle = (i / 8) * math.pi * 2;
      return _Sparkle(
        id: DateTime.now().millisecondsSinceEpoch + i,
        x: center.dx + math.cos(angle) * (30 + _random.nextDouble() * 20),
        y: center.dy + math.sin(angle) * (30 + _random.nextDouble() * 20),
        color: color,
      );
    });

    setState(() => _sparkles.addAll(newSparkles));
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() {
          for (final s in newSparkles) {
            _sparkles.removeWhere((sp) => sp.id == s.id);
          }
        });
      }
    });
  }

  void _resetGame() {
    setState(() {
      _shapes = _buildShapes();
      _allColored = false;
      _sparkles.clear();
    });
    _celebrationCtrl.reset();
  }

  @override
  void dispose() {
    _celebrationCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F0),
      body: SafeArea(
        child: Stack(
          children: [
            // Soft background pattern
            Positioned.fill(
              child: CustomPaint(painter: _DotPatternPainter()),
            ),

            // Main layout
            Column(
              children: [
                _buildHeader(context),
                _buildColorPicker(),
                const SizedBox(height: 8),
                Expanded(
                  child: Stack(
                    children: [
                      // Progress indicator
                      Positioned(
                        top: 0,
                        left: 16,
                        right: 16,
                        child: _buildProgress(),
                      ),

                      // Shapes
                      ...(_shapes.map((shape) => _ShapeWidget(
                            shape: shape,
                            screenSize: size,
                            onTap: () => _tapShape(shape.id),
                            pulseCtrl: _pulseCtrl,
                          ))),

                      // Sparkles
                      ...(_sparkles.map((s) => _SparkleWidget(sparkle: s))),

                      // Celebration overlay
                      if (_allColored) _buildCelebration(size),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppTheme.cardShadow,
              ),
              child: const Icon(Icons.arrow_back_ios_rounded,
                  size: 18, color: AppTheme.textDark),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Color Tap! 🎨',
            style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _resetGame,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppTheme.cardShadow,
              ),
              child: const Icon(Icons.refresh_rounded,
                  size: 22, color: AppTheme.tealMed),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorPicker() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '🎨 Pick a color:',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMedium,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_shapes.where((s) => s.isColored).length}/${_shapes.length} done',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.tealMed,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_palette.length, (i) {
                final isSelected = i == _selectedColorIndex;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedColorIndex = i);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isSelected ? 38 : 32,
                    height: isSelected ? 38 : 32,
                    decoration: BoxDecoration(
                      color: _palette[i],
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: AppTheme.textDark, width: 3)
                          : null,
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: _palette[i].withAlpha((0.5 * 255).round()),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: isSelected
                        ? const Center(
                            child: Icon(Icons.check_rounded,
                                color: Colors.white, size: 16),
                          )
                        : null,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress() {
    final done = _shapes.where((s) => s.isColored).length;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: done / _shapes.length,
          backgroundColor: Colors.white.withAlpha((0.5 * 255).round()),
          valueColor: AlwaysStoppedAnimation<Color>(_palette[_selectedColorIndex]),
          minHeight: 6,
        ),
      ),
    );
  }

  Widget _buildCelebration(Size size) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: _resetGame,
        child: Container(
          color: Colors.black.withAlpha((0.5 * 255).round()),
          child: Center(
            child: Container(
              margin: const EdgeInsets.all(32),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: AppTheme.softShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🎉', style: TextStyle(fontSize: 80)),
                  const SizedBox(height: 16),
                  Text(
                    'Amazing!',
                    style: GoogleFonts.nunito(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You colored all the shapes!\nYou\'re a color master! 🌈',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      color: AppTheme.textMedium,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: _resetGame,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFCBA4), Color(0xFFFFB07B)],
                        ),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Text(
                        '🎨 Play Again!',
                        style: GoogleFonts.nunito(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Shape Types ───────────────────────────────────────────────────────────────
enum ShapeType { star, circle, heart, square, triangle, diamond }

class _ColorShape {
  final int id;
  final ShapeType type;
  final String label;
  final double x;
  final double y;
  final double size;
  Color? fillColor;
  bool isColored = false;

  _ColorShape({
    required this.id,
    required this.type,
    required this.label,
    required this.x,
    required this.y,
    required this.size,
  });
}

class _Sparkle {
  final int id;
  final double x;
  final double y;
  final Color color;

  _Sparkle({
    required this.id,
    required this.x,
    required this.y,
    required this.color,
  });
}

// ─── Shape Widget ──────────────────────────────────────────────────────────────
class _ShapeWidget extends StatefulWidget {
  final _ColorShape shape;
  final Size screenSize;
  final VoidCallback onTap;
  final AnimationController pulseCtrl;

  const _ShapeWidget({
    required this.shape,
    required this.screenSize,
    required this.onTap,
    required this.pulseCtrl,
  });

  @override
  State<_ShapeWidget> createState() => _ShapeWidgetState();
}

class _ShapeWidgetState extends State<_ShapeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _tapCtrl;
  late Animation<double> _tapScale;

  @override
  void initState() {
    super.initState();
    _tapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _tapScale = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _tapCtrl, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _tapCtrl.dispose();
    super.dispose();
  }

  void _onTap() {
    if (!widget.shape.isColored) {
      _tapCtrl.forward(from: 0);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.shape;
    final left = widget.screenSize.width * s.x - s.size / 2;
    final top = widget.screenSize.height * s.y - s.size / 2;

    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        onTap: _onTap,
        child: AnimatedBuilder(
          animation: _tapCtrl,
          builder: (_, child) => Transform.scale(
            scale: _tapScale.value,
            child: child,
          ),
          child: AnimatedBuilder(
            animation: widget.pulseCtrl,
            builder: (_, child) {
              final scale = s.isColored
                  ? 1.0
                  : 1.0 + 0.04 * widget.pulseCtrl.value;
              return Transform.scale(scale: scale, child: child);
            },
            child: SizedBox(
              width: s.size,
              height: s.size,
              child: CustomPaint(
                painter: _ShapePainter(
                  type: s.type,
                  fillColor: s.fillColor ?? const Color(0xFFE8E8E8),
                  isColored: s.isColored,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  final ShapeType type;
  final Color fillColor;
  final bool isColored;

  _ShapePainter({
    required this.type,
    required this.fillColor,
    required this.isColored,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = isColored ? fillColor.withAlpha((0.6 * 255).round()) : const Color(0xFFCCCCCC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    switch (type) {
      case ShapeType.circle:
        canvas.drawCircle(Offset(cx, cy), cx, paint);
        canvas.drawCircle(Offset(cx, cy), cx, borderPaint);
        break;

      case ShapeType.square:
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(4, 4, w - 8, h - 8),
          const Radius.circular(12),
        );
        canvas.drawRRect(rect, paint);
        canvas.drawRRect(rect, borderPaint);
        break;

      case ShapeType.triangle:
        final path = Path()
          ..moveTo(cx, 4)
          ..lineTo(w - 4, h - 4)
          ..lineTo(4, h - 4)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawPath(path, borderPaint);
        break;

      case ShapeType.star:
        final path = _starPath(cx, cy, cx * 0.9, cx * 0.45, 5);
        canvas.drawPath(path, paint);
        canvas.drawPath(path, borderPaint);
        break;

      case ShapeType.heart:
        final path = _heartPath(w, h);
        canvas.drawPath(path, paint);
        canvas.drawPath(path, borderPaint);
        break;

      case ShapeType.diamond:
        final path = Path()
          ..moveTo(cx, 4)
          ..lineTo(w - 4, cy)
          ..lineTo(cx, h - 4)
          ..lineTo(4, cy)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawPath(path, borderPaint);
        break;
    }
  }

  Path _starPath(double cx, double cy, double outerR, double innerR, int points) {
    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final angle = (i * math.pi / points) - math.pi / 2;
      final r = i.isEven ? outerR : innerR;
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    return path..close();
  }

  Path _heartPath(double w, double h) {
    final path = Path();
    path.moveTo(w / 2, h * 0.85);
    path.cubicTo(w * 0.0, h * 0.55, w * 0.0, h * 0.2, w / 2, h * 0.35);
    path.cubicTo(w, h * 0.2, w, h * 0.55, w / 2, h * 0.85);
    return path;
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.fillColor != fillColor || old.isColored != isColored;
}

// ─── Sparkle Widget ────────────────────────────────────────────────────────────
class _SparkleWidget extends StatefulWidget {
  final _Sparkle sparkle;

  const _SparkleWidget({required this.sparkle});

  @override
  State<_SparkleWidget> createState() => _SparkleWidgetState();
}

class _SparkleWidgetState extends State<_SparkleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.sparkle.x - 8,
      top: widget.sparkle.y - 8,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Opacity(
          opacity: (1 - _ctrl.value).clamp(0.0, 1.0),
          child: Transform.scale(
            scale: _ctrl.value,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: widget.sparkle.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Dot Pattern Background ────────────────────────────────────────────────────
class _DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE8E0D8).withAlpha((0.4 * 255).round())
      ..style = PaintingStyle.fill;

    const spacing = 30.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotPatternPainter old) => false;
}
