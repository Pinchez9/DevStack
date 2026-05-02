import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme.dart';
import '../providers/repos_provider.dart';
import '../widgets/shared_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Could not launch $url: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim =
        CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ReposProvider>();
      if (!provider.isLoaded && !provider.isLoading) {
        provider.fetchRepos();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repos = context.watch<ReposProvider>();
    final width = MediaQuery.of(context).size.width;
    final isWeb = width > 900;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: isWeb
                ? _buildWebLayout(repos)
                : _buildMobileLayout(repos),
          ),
        ),
      ),
    );
  }

  // ── Web: two-column layout ──────────────────────────────────────────────────
  Widget _buildWebLayout(ReposProvider repos) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 48),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left column — avatar + name + github
          SizedBox(
            width: 300,
            child: Column(
              children: [
                _buildAvatarWeb(),
                const SizedBox(height: 28),
                _buildGithubCard(true),
              ],
            ),
          ),
          const SizedBox(width: 48),
          // Right column — stats + bio + tags
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                _buildNameWeb(),
                const SizedBox(height: 32),
                _buildStats(repos, true),
                const SizedBox(height: 24),
                _buildBio(true),
                const SizedBox(height: 24),
                _buildTags(true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Mobile: single-column layout ───────────────────────────────────────────
  Widget _buildMobileLayout(ReposProvider repos) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(false, false),
          const SizedBox(height: 28),
          _buildStats(repos, false),
          const SizedBox(height: 20),
          _buildBio(false),
          const SizedBox(height: 20),
          _buildTags(false),
          const SizedBox(height: 28),
          _buildGithubCard(false),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── Web-only avatar (larger, centered in left col) ──────────────────────────
  Widget _buildAvatarWeb() {
    const avatarSize = 220.0;
    const innerSize = avatarSize - 6;
    return Container(
      width: avatarSize,
      height: avatarSize,
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(
          colors: [
            AppColors.accent,
            AppColors.accentBlue,
            Color(0xFFFDCB6E),
            AppColors.accent,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x336C5CE7),
            blurRadius: 40,
            spreadRadius: 6,
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/profile.jpg',
          width: innerSize,
          height: innerSize,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.surface,
            child: const Center(
              child: Text('👨‍💻', style: TextStyle(fontSize: 72)),
            ),
          ),
        ),
      ),
    );
  }

  // ── Web-only name block ─────────────────────────────────────────────────────
  Widget _buildNameWeb() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Peter Munene\nNyaga',
          style: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'MOBILE DEVELOPER · FLUTTER ENGINEER',
          style: TextStyle(
            fontSize: 11,
            color: AppColors.accent,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          '📍 Nairobi, Kenya',
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildHeader(bool isWide, bool isWeb) {
    final avatarSize = isWeb ? 160.0 : isWide ? 130.0 : 110.0;
    final innerSize = avatarSize - 6;

    return Column(
      children: [
        Center(
          child: Container(
            width: avatarSize,
            height: avatarSize,
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  AppColors.accent,
                  AppColors.accentBlue,
                  Color(0xFFFDCB6E),
                  AppColors.accent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x2A6C5CE7),
                  blurRadius: 32,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/profile.jpg',
                width: innerSize,
                height: innerSize,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.surface,
                  child: Center(
                    child: Text('👨‍💻',
                        style: TextStyle(fontSize: isWeb ? 64 : 48)),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: isWeb ? 22 : 16),
        Text(
          'Peter Munene Nyaga',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isWeb ? 32 : 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'MOBILE DEVELOPER · FLUTTER ENGINEER',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isWeb ? 11 : 10,
            color: AppColors.accent,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '📍 Nairobi, Kenya',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isWeb ? 13 : 11,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildStats(ReposProvider repos, bool isWeb) {
    return Row(
      children: [
        StatBox(value: '${repos.allRepos.length}+', label: 'Repos'),
        const SizedBox(width: 10),
        StatBox(value: '3yr', label: 'Exp.'),
        const SizedBox(width: 10),
        StatBox(
          value: '${repos.totalStars}',
          label: 'Stars',
          valueColor: const Color(0xFFFDCB6E),
        ),
        const SizedBox(width: 10),
        StatBox(value: '12', label: 'Clients'),
      ],
    );
  }

  Widget _buildBio(bool isWeb) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWeb ? 20 : 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withOpacity(0.35)),
      ),
      child: Text(
        'Passionate mobile developer with a solid Computer Science foundation. '
        'I craft beautiful, performant Flutter apps with clean architecture '
        'and pixel-perfect UI. Based in Kenya 🇰🇪',
        style: TextStyle(
          fontSize: isWeb ? 14.5 : 12.5,
          color: AppColors.textMuted,
          height: 1.75,
        ),
      ),
    );
  }

  Widget _buildTags(bool isWeb) {
    const tags = [
      ('Flutter', true),
      ('Dart', true),
      ('Firebase', false),
      ('REST APIs', false),
      ('UI/UX', false),
      ('Provider', false),
      ('Git', false),
      ('CS', false),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SKILLS',
          style: TextStyle(
            fontSize: isWeb ? 11 : 10,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: tags
              .map((t) => _TagChip(label: t.$1, isAccent: t.$2, isWeb: isWeb))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildGithubCard(bool isWeb) {
    return GestureDetector(
      onTap: () => _launch('https://github.com/Pinchez9'),
      child: Container(
        padding: EdgeInsets.all(isWeb ? 18 : 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: isWeb ? 52 : 42,
              height: isWeb ? 52 : 42,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border.withOpacity(0.4)),
              ),
              child: Center(
                child: Text('🐙',
                    style: TextStyle(fontSize: isWeb ? 26 : 20)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GitHub',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      fontSize: isWeb ? 15 : 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'github.com/Pinchez9',
                    style: TextStyle(
                      fontSize: isWeb ? 12 : 10.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 13, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}

// ─── Tag Chip ────────────────────────────────────────────────────────────────
class _TagChip extends StatelessWidget {
  final String label;
  final bool isAccent;
  final bool isWeb;

  const _TagChip({required this.label, this.isAccent = false, this.isWeb = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWeb ? 16 : 12,
        vertical: isWeb ? 7 : 5,
      ),
      decoration: BoxDecoration(
        color: isAccent
            ? AppColors.accent.withOpacity(0.08)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: isAccent
              ? AppColors.accent.withOpacity(0.3)
              : AppColors.border.withOpacity(0.4),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: isWeb ? 13 : 11,
          fontWeight: FontWeight.w500,
          color: isAccent ? AppColors.accent : AppColors.textMuted,
        ),
      ),
    );
  }
}