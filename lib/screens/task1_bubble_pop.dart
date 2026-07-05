import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ──────────────────────────────────────────────────────────────────────────────
// TASK 1 – 5-Minute Engagement Loop: Bubble Pop
// Activity: Bubbles float up the screen. Child taps them to pop (visual burst).
// Timer: 5 minutes countdown.
// When time runs out: celebration + score + play again.
// WHY a 3-year-old loves it: big colorful targets, immediate tactile feedback,
// satisfying pop sound, and the thrill of beating the clock.
// ──────────────────────────────────────────────────────────────────────────────

class Task1BubblePop extends StatefulWidget {
  const Task1BubblePop({super.key});

  @override
  State<Task1BubblePop> createState() => _Task1BubblePopState();
}

class _Task1BubblePopState extends State<Task1BubblePop>
    with TickerProviderStateMixin {
  static const int totalSeconds = 5 * 60; // 5 minutes

  final List<_Bubble> _bubbles = [];
  final List<_PopEffect> _popEffects = [];
  final math.Random _random = math.Random();

  late Timer _gameTimer;
  late Timer _spawnTimer;
  int _secondsLeft = totalSeconds;
  int _score = 0;
  bool _isPlaying = false;
  bool _isGameOver = false;

  late AnimationController _timerPulse;
  late AnimationController _celebrationCtrl;

  @override
  void initState() {
    super.initState();
    _timerPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _celebrationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _gameTimer.cancel();
    _spawnTimer.cancel();
    _timerPulse.dispose();
    _celebrationCtrl.dispose();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _isPlaying = true;
      _isGameOver = false;
      _score = 0;
      _secondsLeft = totalSeconds;
      _bubbles.clear();
      _popEffects.clear();
    });

    _gameTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        t.cancel();
        _spawnTimer.cancel();
        setState(() {
          _isPlaying = false;
          _isGameOver = true;
          _bubbles.clear();
        });
      }
    });

    _spawnTimer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      if (mounted && _isPlaying) _spawnBubble();
    });
  }

  void _spawnBubble() {
    const emojis = ['🫧', '🟡', '🔵', '🟢', '🔴', '🟣', '🟠', '⭕'];
    const colors = [
      Color(0xFF8ECAE6),
      Color(0xFFA8D5B5),
      Color(0xFFFFCBA4),
      Color(0xFFF8BBD0),
      Color(0xFFD0B4E8),
      Color(0xFFFFD166),
    ];

    final id = _random.nextInt(999999);
    final size = 50.0 + _random.nextDouble() * 40;
    final screenWidth = MediaQuery.of(context).size.width;
    final x = _random.nextDouble() * (screenWidth - size - 20) + 10;
    final color = colors[_random.nextInt(colors.length)];
    final speed = 100 + _random.nextDouble() * 80;

    final ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (3000 / (speed / 100)).round()),
    );

    final bubble = _Bubble(
      id: id,
      x: x,
      size: size,
      color: color,
      emoji: emojis[_random.nextInt(emojis.length)],
      controller: ctrl,
    );

    setState(() => _bubbles.add(bubble));

    ctrl.forward().then((_) {
      if (mounted) {
        setState(() => _bubbles.removeWhere((b) => b.id == id));
        ctrl.dispose();
      }
    });
  }

  void _popBubble(_Bubble bubble) {
    HapticFeedback.mediumImpact();
    final pop = _PopEffect(
      id: bubble.id,
      x: bubble.x,
      color: bubble.color,
      size: bubble.size,
    );
    setState(() {
      _bubbles.removeWhere((b) => b.id == bubble.id);
      _popEffects.add(pop);
      _score++;
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _popEffects.removeWhere((p) => p.id == bubble.id));
      }
    });
    bubble.controller.dispose();
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Color get _timerColor {
    if (_secondsLeft > 120) return AppTheme.mintGreen;
    if (_secondsLeft > 30) return AppTheme.yellowWarm;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F8FF),
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE8F4FD), Color(0xFFF5F0FF)],
              ),
            ),
          ),

          // Bubbles
          if (_isPlaying) ...[
            ...(_bubbles.map((b) => _BubbleWidget(
                  bubble: b,
                  screenHeight: size.height,
                  onPop: () => _popBubble(b),
                ))),
            ...(_popEffects.map((p) => _PopEffectWidget(effect: p))),
          ],

          // UI overlay
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                if (!_isPlaying && !_isGameOver) _buildStartScreen(),
                if (_isPlaying) _buildGameHUD(),
                if (_isGameOver) _buildGameOverScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppTheme.cardShadow,
              ),
              child: const Icon(Icons.arrow_back_ios_rounded, size: 18,
                  color: AppTheme.textDark),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Bubble Pop 🫧',
            style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const Spacer(),
          if (_isPlaying)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.yellowWarm.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Text('⭐', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 4),
                  Text(
                    '$_score',
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFCC9B00),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGameHUD() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: _secondsLeft / totalSeconds,
                backgroundColor: Colors.white.withOpacity(0.5),
                valueColor: AlwaysStoppedAnimation<Color>(_timerColor),
                minHeight: 10,
              ),
            ),
          ),
          const SizedBox(width: 12),
          AnimatedBuilder(
            animation: _timerPulse,
            builder: (_, __) => Transform.scale(
              scale: _secondsLeft <= 30
                  ? 1.0 + 0.05 * _timerPulse.value
                  : 1.0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _timerColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _timerColor, width: 1.5),
                ),
                child: Text(
                  _formatTime(_secondsLeft),
                  style: GoogleFonts.nunito(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _timerColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartScreen() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🫧', style: TextStyle(fontSize: 100)),
            const SizedBox(height: 24),
            Text(
              'Bubble Pop!',
              style: GoogleFonts.nunito(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Tap the bubbles as fast as you can!\nYou have 5 minutes. Ready?',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  color: AppTheme.textMedium,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 32),
            GestureDetector(
              onTap: _startGame,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8ECAE6), Color(0xFF6BB8CC)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8ECAE6).withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Text(
                  '🎮 Start Game!',
                  style: GoogleFonts.nunito(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverScreen() {
    final isPerfect = _score >= 30;
    final isGood = _score >= 15;

    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isPerfect ? '🏆' : isGood ? '⭐' : '🎉',
              style: const TextStyle(fontSize: 90),
            ),
            const SizedBox(height: 20),
            Text(
              isPerfect
                  ? 'Amazing!'
                  : isGood
                      ? 'Great job!'
                      : 'Well done!',
              style: GoogleFonts.nunito(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Time\'s up!',
              style: GoogleFonts.nunito(
                fontSize: 18,
                color: AppTheme.textLight,
              ),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(24),
              margin: const EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: [
                  Text(
                    'Bubbles Popped',
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      color: AppTheme.textLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_score',
                    style: GoogleFonts.nunito(
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.tealMed,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: _startGame,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFA8D5B5), Color(0xFF7DC99A)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.mintGreen.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Text(
                  '🔄 Play Again!',
                  style: GoogleFonts.nunito(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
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

// ─── Bubble Model ──────────────────────────────────────────────────────────────
class _Bubble {
  final int id;
  final double x;
  final double size;
  final Color color;
  final String emoji;
  final AnimationController controller;

  _Bubble({
    required this.id,
    required this.x,
    required this.size,
    required this.color,
    required this.emoji,
    required this.controller,
  });
}

class _PopEffect {
  final int id;
  final double x;
  final Color color;
  final double size;

  _PopEffect({
    required this.id,
    required this.x,
    required this.color,
    required this.size,
  });
}

// ─── Bubble Widget ─────────────────────────────────────────────────────────────
class _BubbleWidget extends StatelessWidget {
  final _Bubble bubble;
  final double screenHeight;
  final VoidCallback onPop;

  const _BubbleWidget({
    required this.bubble,
    required this.screenHeight,
    required this.onPop,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: bubble.controller,
      builder: (context, child) {
        final progress = bubble.controller.value;
        final y = screenHeight * (1 - progress) - bubble.size;
        final wobble = math.sin(progress * math.pi * 4) * 8;

        return Positioned(
          left: bubble.x + wobble,
          top: y,
          child: GestureDetector(
            onTap: onPop,
            child: Container(
              width: bubble.size,
              height: bubble.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.3, -0.3),
                  colors: [
                    bubble.color.withOpacity(0.9),
                    bubble.color.withOpacity(0.6),
                  ],
                ),
                border: Border.all(
                  color: bubble.color.withOpacity(0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: bubble.color.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: bubble.size * 0.25,
                  height: bubble.size * 0.15,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Pop Effect Widget ─────────────────────────────────────────────────────────
class _PopEffectWidget extends StatefulWidget {
  final _PopEffect effect;

  const _PopEffectWidget({required this.effect});

  @override
  State<_PopEffectWidget> createState() => _PopEffectWidgetState();
}

class _PopEffectWidgetState extends State<_PopEffectWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();

    _scale = Tween<double>(begin: 0.5, end: 1.8).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Positioned(
      left: widget.effect.x,
      top: screenHeight * 0.5,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Opacity(
          opacity: _opacity.value,
          child: Transform.scale(
            scale: _scale.value,
            child: Container(
              width: widget.effect.size,
              height: widget.effect.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.effect.color,
                  width: 3,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
