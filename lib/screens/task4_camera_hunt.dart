import 'dart:io';
import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../theme/app_theme.dart';

// ──────────────────────────────────────────────────────────────────────────────
// TASK 4 – Live Device-Integration Feature: Photo Scavenger Hunt
// "Snap 5 things around you!" — Camera + ML image labeling
// Child taps snap → ML identifies the object → reward shown
// After 5 finds → Trophy celebration
// ──────────────────────────────────────────────────────────────────────────────

class Task4CameraHunt extends StatefulWidget {
  const Task4CameraHunt({super.key});

  @override
  State<Task4CameraHunt> createState() => _Task4CameraHuntState();
}

class _Task4CameraHuntState extends State<Task4CameraHunt>
    with TickerProviderStateMixin {
  // Camera
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraReady = false;
  bool _isCameraError = false;
  String _cameraErrorMsg = '';

  // ML
  ImageLabeler? _labeler;
  bool _isLabeling = false;

  // Game State
  final List<_ScavengerFind> _finds = [];
  static const int _targetFinds = 5;
  bool _isComplete = false;
  bool _isProcessing = false;
  String? _lastLabel;
  double? _lastConfidence;
  bool _showResult = false;

  // Animations
  late AnimationController _flashCtrl;
  late AnimationController _rewardCtrl;
  late AnimationController _celebrationCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _flashOpacity;
  late Animation<double> _rewardScale;

  @override
  void initState() {
    super.initState();

    _flashCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _flashOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flashCtrl, curve: Curves.easeOut),
    );

    _rewardCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _rewardScale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _rewardCtrl, curve: Curves.elasticOut),
    );

    _celebrationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _initCamera();
    _initMLKit();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        setState(() {
          _isCameraError = true;
          _cameraErrorMsg = 'No camera found on this device.';
        });
        return;
      }

      _cameraController = CameraController(
        _cameras!.first,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _cameraController!.initialize();
      if (mounted) {
        setState(() => _isCameraReady = true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCameraError = true;
          _cameraErrorMsg = 'Camera error: ${e.toString()}';
        });
      }
    }
  }

  Future<void> _initMLKit() async {
    final options = ImageLabelerOptions(confidenceThreshold: 0.55);
    _labeler = ImageLabeler(options: options);
  }

  Future<void> _captureAndLabel() async {
    if (_isProcessing || !_isCameraReady || _cameraController == null) return;
    if (_finds.length >= _targetFinds) return;

    HapticFeedback.heavyImpact();
    setState(() {
      _isProcessing = true;
      _showResult = false;
    });

    // Flash effect
    _flashCtrl.forward(from: 0).then((_) => _flashCtrl.reverse());

    try {
      final XFile picture = await _cameraController!.takePicture();
      final inputImage = InputImage.fromFilePath(picture.path);

      if (_labeler == null) {
        _labeler = ImageLabeler(options: ImageLabelerOptions(
          confidenceThreshold: 0.55,
        ));
      }

      final labels = await _labeler!.processImage(inputImage);

      String label = 'Something cool!';
      double confidence = 0.8;

      if (labels.isNotEmpty) {
        final best = labels.reduce(
          (a, b) => a.confidence > b.confidence ? a : b,
        );
        label = _cleanLabel(best.label);
        confidence = best.confidence;
      }

      final emoji = _emojiForLabel(label);
      final find = _ScavengerFind(
        label: label,
        emoji: emoji,
        confidence: confidence,
        imagePath: picture.path,
      );

      setState(() {
        _finds.add(find);
        _lastLabel = label;
        _lastConfidence = confidence;
        _isProcessing = false;
        _showResult = true;
      });

      _rewardCtrl.forward(from: 0);

      if (_finds.length >= _targetFinds) {
        await Future.delayed(const Duration(milliseconds: 1200));
        if (mounted) {
          setState(() => _isComplete = true);
          _celebrationCtrl.forward();
        }
      } else {
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) setState(() => _showResult = false);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Oops! Try again: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _cleanLabel(String label) {
    return label
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  String _emojiForLabel(String label) {
    final lower = label.toLowerCase();
    if (lower.contains('flower') || lower.contains('plant') || lower.contains('rose')) return '🌸';
    if (lower.contains('tree') || lower.contains('leaf') || lower.contains('grass')) return '🌿';
    if (lower.contains('dog') || lower.contains('puppy')) return '🐶';
    if (lower.contains('cat') || lower.contains('kitten')) return '🐱';
    if (lower.contains('bird')) return '🐦';
    if (lower.contains('car') || lower.contains('vehicle')) return '🚗';
    if (lower.contains('phone') || lower.contains('mobile')) return '📱';
    if (lower.contains('book') || lower.contains('paper')) return '📚';
    if (lower.contains('bottle') || lower.contains('cup') || lower.contains('glass')) return '🥤';
    if (lower.contains('food') || lower.contains('fruit') || lower.contains('apple')) return '🍎';
    if (lower.contains('chair') || lower.contains('furniture')) return '🪑';
    if (lower.contains('person') || lower.contains('face') || lower.contains('human')) return '👤';
    if (lower.contains('sky') || lower.contains('cloud')) return '☁️';
    if (lower.contains('water') || lower.contains('ocean') || lower.contains('sea')) return '💧';
    if (lower.contains('light') || lower.contains('lamp')) return '💡';
    if (lower.contains('window') || lower.contains('door')) return '🪟';
    if (lower.contains('toy')) return '🧸';
    if (lower.contains('ball')) return '⚽';
    if (lower.contains('computer') || lower.contains('laptop') || lower.contains('screen')) return '💻';
    return '⭐';
  }

  void _resetGame() {
    setState(() {
      _finds.clear();
      _isComplete = false;
      _showResult = false;
      _lastLabel = null;
    });
    _celebrationCtrl.reset();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _labeler?.close();
    _flashCtrl.dispose();
    _rewardCtrl.dispose();
    _celebrationCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Camera or placeholder
            _buildCameraView(),

            // Dark overlay at top for header
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 120,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),
            ),

            // Dark overlay at bottom for controls
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 240,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),
            ),

            // Flash animation
            if (_isProcessing)
              AnimatedBuilder(
                animation: _flashCtrl,
                builder: (_, __) => Opacity(
                  opacity: _flashOpacity.value * 0.7,
                  child: Container(color: Colors.white),
                ),
              ),

            // Header
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildHeader(),
            ),

            // Finds progress strip
            Positioned(
              top: 72,
              left: 16,
              right: 16,
              child: _buildFindsStrip(),
            ),

            // Result popup
            if (_showResult && _lastLabel != null)
              Positioned(
                top: MediaQuery.of(context).size.height * 0.25,
                left: 32,
                right: 32,
                child: _buildResultBadge(),
              ),

            // Capture button & instructions
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomControls(),
            ),

            // Celebration overlay
            if (_isComplete) _buildCelebrationOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraView() {
    if (_isCameraError) {
      return Container(
        color: const Color(0xFF1A1A2E),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('📷', style: TextStyle(fontSize: 80)),
              const SizedBox(height: 16),
              Text(
                _cameraErrorMsg,
                style: GoogleFonts.nunito(
                  color: Colors.white70,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Camera permission required.\nThis demo shows the full UI.',
                style: GoogleFonts.nunito(
                  color: Colors.white38,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Demo mode button
              GestureDetector(
                onTap: _demoCapture,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF8BBD0), Color(0xFFF48FB1)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Text(
                    '🎮 Demo Mode',
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isCameraReady || _cameraController == null) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 16),
              Text(
                'Starting camera...',
                style: GoogleFonts.nunito(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _cameraController!.value.previewSize!.height,
          height: _cameraController!.value.previewSize!.width,
          child: CameraPreview(_cameraController!),
        ),
      ),
    );
  }

  Widget _buildHeader() {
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
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back_ios_rounded,
                  size: 18, color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Photo Hunt! 📸',
                style: GoogleFonts.nunito(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                'Find ${_targetFinds - _finds.length} more things!',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.yellowWarm.withOpacity(0.3),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.yellowWarm, width: 1),
            ),
            child: Text(
              '${_finds.length} / $_targetFinds',
              style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.yellowWarm,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFindsStrip() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_targetFinds, (i) {
        final found = i < _finds.length;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: found ? 42 : 36,
          height: found ? 42 : 36,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: found
                ? AppTheme.yellowWarm.withOpacity(0.9)
                : Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: found ? AppTheme.yellowWarm : Colors.white54,
              width: 2,
            ),
          ),
          child: Center(
            child: found
                ? Text(
                    _finds[i].emoji,
                    style: const TextStyle(fontSize: 18),
                  )
                : Text(
                    '${i + 1}',
                    style: GoogleFonts.nunito(
                      color: Colors.white54,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        );
      }),
    );
  }

  Widget _buildResultBadge() {
    return ScaleTransition(
      scale: _rewardScale,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _emojiForLabel(_lastLabel ?? ''),
              style: const TextStyle(fontSize: 60),
            ),
            const SizedBox(height: 8),
            Text(
              '🎉 You found...',
              style: GoogleFonts.nunito(
                fontSize: 14,
                color: AppTheme.textLight,
              ),
            ),
            Text(
              _lastLabel ?? 'Something!',
              style: GoogleFonts.nunito(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            if (_lastConfidence != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.mintLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${(_lastConfidence! * 100).round()}% sure!',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.mintGreen,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Text('⭐⭐⭐', style: TextStyle(fontSize: 22)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_isCameraError)
            Text(
              'Point at something and tap! 👇',
              style: GoogleFonts.nunito(
                fontSize: 14,
                color: Colors.white70,
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Reset button
              GestureDetector(
                onTap: _resetGame,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.refresh_rounded,
                      color: Colors.white, size: 26),
                ),
              ),
              const SizedBox(width: 32),
              // Capture button
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, child) => Transform.scale(
                  scale: _isProcessing
                      ? 1.0 + 0.05 * _pulseCtrl.value
                      : 1.0,
                  child: child,
                ),
                child: GestureDetector(
                  onTap: _isCameraError ? _demoCapture : _captureAndLabel,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: _isProcessing ? 72 : 80,
                    height: _isProcessing ? 72 : 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: _isProcessing
                            ? [const Color(0xFFA8D5B5), const Color(0xFF7DC99A)]
                            : [const Color(0xFFF8BBD0), const Color(0xFFF48FB1)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (_isProcessing
                              ? AppTheme.mintGreen
                              : AppTheme.pinkSoft)
                              .withOpacity(0.6),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: _isProcessing
                          ? const SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text('📸',
                              style: TextStyle(fontSize: 34)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 32),
              // Finds list button
              GestureDetector(
                onTap: _showFindsSheet,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.list_rounded,
                      color: Colors.white, size: 26),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCelebrationOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.85),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: AppTheme.softShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🏆', style: TextStyle(fontSize: 80)),
                    const SizedBox(height: 16),
                    Text(
                      'Hunt Complete!',
                      style: GoogleFonts.nunito(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You found all 5 things!\nYou\'re an explorer! 🌟',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        color: AppTheme.textMedium,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // List of finds
                    ..._finds.map((f) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Text(f.emoji,
                                  style: const TextStyle(fontSize: 24)),
                              const SizedBox(width: 12),
                              Text(
                                f.label,
                                style: GoogleFonts.nunito(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${(f.confidence * 100).round()}%',
                                style: GoogleFonts.nunito(
                                  fontSize: 13,
                                  color: AppTheme.textLight,
                                ),
                              ),
                            ],
                          ),
                        )),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: AppTheme.peachLight,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '🏠 Home',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.nunito(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textDark,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: _resetGame,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFF8BBD0),
                                    Color(0xFFF48FB1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '🔄 Again!',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.nunito(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showFindsSheet() {
    if (_finds.isEmpty) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🌟 Found so far',
              style: GoogleFonts.nunito(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 12),
            ..._finds.map((f) => ListTile(
                  leading: Text(f.emoji,
                      style: const TextStyle(fontSize: 30)),
                  title: Text(f.label,
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      )),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.mintLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${(f.confidence * 100).round()}%',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.mintGreen,
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  // Demo mode: simulate finding objects without camera
  final _demoObjects = [
    ('Flower', 0.92),
    ('Book', 0.87),
    ('Water Bottle', 0.85),
    ('Chair', 0.90),
    ('Lamp', 0.88),
  ];

  void _demoCapture() {
    if (_isProcessing) return;
    if (_finds.length >= _targetFinds) return;

    HapticFeedback.heavyImpact();
    setState(() {
      _isProcessing = true;
      _showResult = false;
    });

    _flashCtrl.forward(from: 0).then((_) => _flashCtrl.reverse());

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;

      final idx = _finds.length;
      final obj = _demoObjects[idx % _demoObjects.length];
      final find = _ScavengerFind(
        label: obj.$1,
        emoji: _emojiForLabel(obj.$1),
        confidence: obj.$2,
        imagePath: '',
      );

      setState(() {
        _finds.add(find);
        _lastLabel = obj.$1;
        _lastConfidence = obj.$2;
        _isProcessing = false;
        _showResult = true;
      });

      _rewardCtrl.forward(from: 0);

      if (_finds.length >= _targetFinds) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted) {
            setState(() => _isComplete = true);
            _celebrationCtrl.forward();
          }
        });
      } else {
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) setState(() => _showResult = false);
        });
      }
    });
  }
}

// ─── Data Models ───────────────────────────────────────────────────────────────
class _ScavengerFind {
  final String label;
  final String emoji;
  final double confidence;
  final String imagePath;

  _ScavengerFind({
    required this.label,
    required this.emoji,
    required this.confidence,
    required this.imagePath,
  });
}
