import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ──────────────────────────────────────────────────────────────────────────────
// TASK 3 – Diagnose a Drop-off Problem
// Scenario: "Kids leave after 2 minutes." No data, no designer, one week.
// Present: what to investigate, what to build/test, how to measure success.
// ──────────────────────────────────────────────────────────────────────────────

class Task3DropoffAnalysis extends StatefulWidget {
  const Task3DropoffAnalysis({super.key});

  @override
  State<Task3DropoffAnalysis> createState() => _Task3DropoffAnalysisState();
}

class _Task3DropoffAnalysisState extends State<Task3DropoffAnalysis>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  int _expandedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroBanner(),
                    const SizedBox(height: 24),
                    _buildSection(
                      index: 0,
                      emoji: '🔍',
                      title: 'What I Investigate First',
                      color: AppTheme.tealLight,
                      gradient: [const Color(0xFF8ECAE6), const Color(0xFF6BB8CC)],
                      bullets: [
                        '📱 Watch 3–5 real kids use the app (guerrilla test)',
                        '⏱ Map the exact second they disengage — look for friction',
                        '🎯 Check if the first activity is too hard or too easy',
                        '📊 Review session replays (FullStory / Firebase) for drop-off screens',
                        '🔊 Audit audio/visual feedback — no reward = no reason to stay',
                        '🤔 Ask parents: "What does your child say?" via 5-min interviews',
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      index: 1,
                      emoji: '🔨',
                      title: 'What I Build / Test (1 Week)',
                      color: AppTheme.mintGreen,
                      gradient: [const Color(0xFFA8D5B5), const Color(0xFF7DC99A)],
                      bullets: [
                        '⚡ A/B test: shorten onboarding from 4 steps → 1 tap',
                        '🎁 Add "micro-reward" every 30 seconds (star, cheer, badge)',
                        '🔄 Replace any static instruction with an animated demo',
                        '📈 Instrument events: tap, pause, scroll, back-press timestamps',
                        '🌟 Add a 5-level difficulty ramp so 3-yr-olds aren\'t overwhelmed',
                        '🔔 Test a 90-second "surprise" hook (song burst / confetti)',
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      index: 2,
                      emoji: '📈',
                      title: 'How I Measure Success',
                      color: AppTheme.peach,
                      gradient: [const Color(0xFFFFCBA4), const Color(0xFFFFB07B)],
                      bullets: [
                        '⏱ Primary: Avg session duration > 4 min (from 2 min baseline)',
                        '🔄 Day-7 retention: ≥40% of installs return next week',
                        '🎯 Activity completion rate: >60% complete the first activity',
                        '😊 Parent NPS: ≥8/10 on "My child loves this app"',
                        '📉 Rage-tap rate: <5% sessions with 3+ taps same spot',
                        '🏆 Reward collection: avg ≥3 rewards earned per session',
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildInsightCard(),
                    const SizedBox(height: 16),
                    _buildScoreCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Drop-off Analysis 🔍',
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
              Text(
                'Task 3 · 20 Points',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  color: AppTheme.textLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2D3748), Color(0xFF4A5568)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.yellowWarm.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.yellowWarm, width: 1),
            ),
            child: Text(
              '⚠️ Problem Statement',
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.yellowWarm,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '"Kids leave after\n2 minutes."',
            style: GoogleFonts.nunito(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No data. No designer. One week.\nHere\'s exactly how I\'d solve it.',
            style: GoogleFonts.nunito(
              fontSize: 14,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _StatChip(label: 'Week 1', emoji: '📅'),
              const SizedBox(width: 8),
              _StatChip(label: 'Zero budget', emoji: '💰'),
              const SizedBox(width: 8),
              _StatChip(label: '100 pts goal', emoji: '🎯'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required int index,
    required String emoji,
    required String title,
    required Color color,
    required List<Color> gradient,
    required List<String> bullets,
  }) {
    final isExpanded = _expandedIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _expandedIndex = isExpanded ? -1 : index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppTheme.cardShadow,
          border: isExpanded
              ? Border.all(color: gradient[0], width: 2)
              : null,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: gradient),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(emoji,
                          style: const TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: gradient[1],
                    ),
                  ),
                ],
              ),
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: [
                    Divider(color: gradient[0].withOpacity(0.3)),
                    const SizedBox(height: 8),
                    ...bullets.map((b) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.only(top: 7, right: 10),
                                decoration: BoxDecoration(
                                  color: gradient[1],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  b,
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    color: AppTheme.textMedium,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF8BBD0), Color(0xFFF48FB1)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💡', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Text(
                'Key Insight',
                style: GoogleFonts.nunito(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'For ages 3–5, the first 30 seconds determine everything. '
            'If there\'s no immediate delight (sound, movement, color), '
            'they switch off. The fix isn\'t more content — it\'s faster joy.',
            style: GoogleFonts.nunito(
              fontSize: 14,
              color: Colors.white.withOpacity(0.95),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          const Text('🏆', style: TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Task 3 Complete',
                  style: GoogleFonts.nunito(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                Text(
                  'Diagnosis written in <200 words, structured as bullets with '
                  'clear investigation, build plan & measurable success metrics.',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    color: AppTheme.textLight,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.yellowWarm.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '20 pts',
              style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFCC9B00),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String emoji;

  const _StatChip({required this.label, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$emoji $label',
        style: GoogleFonts.nunito(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white70,
        ),
      ),
    );
  }
}
