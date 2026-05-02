import 'package:devstack/core/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/shared_widgets.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Could not launch $url: $e');
    }
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied: $text',
          style: const TextStyle(color: Colors.black, fontSize: 12),
        ),
        backgroundColor: AppColors.accent,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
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
              const SectionTitle(label: "Get In Touch", title: "Contact"),
              const SizedBox(height: 8),
              const Text(
                "Let's build something great together.",
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 24),

              _buildAvailability(),
              const SizedBox(height: 24),

              _ContactLink(
                icon: '✉️',
                platform: 'Email',
                handle: 'pmunene728@gmail.com',
                color: AppColors.accent,
                isHighlight: true,
                onTap: () => _launch('mailto:pmunene728@gmail.com'),
                onLongPress: () =>
                    _copyToClipboard(context, 'pmunene728@gmail.com'),
              ),
              const SizedBox(height: 10),
              _ContactLink(
                icon: '🐙',
                platform: 'GitHub',
                handle: 'github.com/Pinchez9',
                color: AppColors.accentBlue,
                onTap: () => _launch('https://github.com/Pinchez9'),
                onLongPress: () =>
                    _copyToClipboard(context, 'https://github.com/Pinchez9'),
              ),
              const SizedBox(height: 10),
              _ContactLink(
                icon: '💬',
                platform: 'WhatsApp',
                handle: '+254 741 902 119',
                color: const Color(0xFF25D366),
                onTap: () => _launch('https://wa.me/254741902119'),
                onLongPress: () =>
                    _copyToClipboard(context, '+254741902119'),
              ),
              const SizedBox(height: 10),
              _ContactLink(
                icon: '𝕏',
                platform: 'Twitter / X',
                handle: '@PincHez_petr',
                color: AppColors.textMuted,
                onTap: () =>
                    _launch('https://twitter.com/PincHez_petr'),
                onLongPress: () =>
                    _copyToClipboard(context, '@PincHez_petr'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvailability() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          _PulsingDot(),
          const SizedBox(width: 10),
          const Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Available ',
                    style: TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 12),
                  ),
                  TextSpan(
                    text: 'for freelance & full-time opportunities',
                    style: TextStyle(
                        color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Pulsing Dot ──────────────────────────────────────────────────────────────
class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.5, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.accent.withOpacity(_anim.value),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withOpacity(_anim.value * 0.5),
              blurRadius: 6,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Contact Link ─────────────────────────────────────────────────────────────
class _ContactLink extends StatelessWidget {
  final String icon;
  final String platform;
  final String handle;
  final Color color;
  final bool isHighlight;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ContactLink({
    required this.icon,
    required this.platform,
    required this.handle,
    required this.color,
    required this.onTap,
    required this.onLongPress,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isHighlight ? color.withOpacity(0.06) : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isHighlight
                ? color.withOpacity(0.25)
                : AppColors.border.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child:
                    Text(icon, style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    platform,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    handle,
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 12,
              color: isHighlight ? color : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}