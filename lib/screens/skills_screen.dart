import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../core/theme.dart';
import '../widgets/shared_widgets.dart';

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  final List<Map<String, dynamic>> _topSkills = const [
    {'name': 'Flutter', 'level': 0.92, 'color': AppColors.accent},
    {'name': 'Dart', 'level': 0.90, 'color': AppColors.accentBlue},
    {'name': 'Firebase', 'level': 0.85, 'color': AppColors.accentRed},
    {'name': 'Git', 'level': 0.90, 'color': Color(0xFFFFB347)},
  ];

  final List<Map<String, dynamic>> _categories = const [
    {
      'category': 'Mobile Development',
      'color': AppColors.accent,
      'skills': [
        {'name': 'Flutter', 'level': 0.92},
        {'name': 'Dart', 'level': 0.90},
        {'name': 'Android SDK', 'level': 0.75},
        {'name': 'iOS/Swift', 'level': 0.65},
      ],
    },
    {
      'category': 'Backend & Cloud',
      'color': AppColors.accentBlue,
      'skills': [
        {'name': 'Firebase', 'level': 0.85},
        {'name': 'REST APIs', 'level': 0.88},
        {'name': 'Supabase', 'level': 0.72},
        {'name': 'Node.js', 'level': 0.60},
      ],
    },
    {
      'category': 'Computer Science',
      'color': AppColors.accentRed,
      'skills': [
        {'name': 'Data Structures', 'level': 0.88},
        {'name': 'Algorithms', 'level': 0.82},
        {'name': 'OOP Design', 'level': 0.92},
        {'name': 'System Design', 'level': 0.75},
      ],
    },
    {
      'category': 'Tools & Workflow',
      'color': Color(0xFFFFB347),
      'skills': [
        {'name': 'Git & GitHub', 'level': 0.90},
        {'name': 'VS Code', 'level': 0.95},
        {'name': 'Figma', 'level': 0.72},
        {'name': 'Postman', 'level': 0.80},
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      _topSkills.length,
      (i) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 800 + i * 150),
      ),
    );
    _animations = _controllers.map((c) {
      return CurvedAnimation(parent: c, curve: Curves.easeOutCubic);
    }).toList();

    Future.delayed(const Duration(milliseconds: 200), () {
      for (final c in _controllers) c.forward();
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(label: '', title: 'Skills'),
              const SizedBox(height: 24),

              // Radial top skills
              _buildRadialRow(),
              const SizedBox(height: 32),

              // Bar chart categories
              ...List.generate(
                _categories.length,
                (i) => _buildCategory(
                    _categories[i], i * 100),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadialRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(_topSkills.length, (i) {
        final s = _topSkills[i];
        return AnimatedBuilder(
          animation: _animations[i],
          builder: (ctx, _) {
            final val = _animations[i].value * (s['level'] as double);
            return _RadialSkill(
              name: s['name'],
              level: val,
              targetLevel: s['level'],
              color: s['color'],
            );
          },
        );
      }),
    );
  }

  Widget _buildCategory(Map<String, dynamic> cat, int delayMs) {
    final color = cat['color'] as Color;
    final skills = cat['skills'] as List<Map<String, dynamic>>;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      builder: (ctx, val, child) => Opacity(opacity: val, child: child),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category header
            Row(
              children: [
                Text(
                  cat['category'],
                  style: TextStyle(
                    fontSize: 10,
                    color: color,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    height: 1,
                    color: color.withOpacity(0.15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...skills.map((s) => _SkillBar(
                  name: s['name'],
                  level: s['level'],
                  color: color,
                )),
          ],
        ),
      ),
    );
  }
}

// ─── Radial Skill ─────────────────────────────────────────────────────────────
class _RadialSkill extends StatelessWidget {
  final String name;
  final double level;
  final double targetLevel;
  final Color color;

  const _RadialSkill({
    required this.name,
    required this.level,
    required this.targetLevel,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: CustomPaint(
            painter: _RadialPainter(level: level, color: color),
            child: Center(
              child: Text(
                '${(targetLevel * 100).toInt()}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          style: const TextStyle(
            fontSize: 9,
            color: AppColors.textMuted,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _RadialPainter extends CustomPainter {
  final double level;
  final Color color;

  _RadialPainter({required this.level, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 4;
    const strokeW = 4.0;

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.card
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW,
    );

    // Fill
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * level,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RadialPainter old) => old.level != level;
}

// ─── Skill Bar ────────────────────────────────────────────────────────────────
class _SkillBar extends StatelessWidget {
  final String name;
  final double level;
  final Color color;

  const _SkillBar({
    required this.name,
    required this.level,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              name,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: level),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (ctx, val, _) {
                return Stack(
                  children: [
                    Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: val,
                      child: Container(
                        height: 5,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [color, color.withOpacity(0.5)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${(level * 100).toInt()}%',
            style: const TextStyle(
                fontSize: 9, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}