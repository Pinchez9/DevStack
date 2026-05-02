import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme.dart';
import '../models/repo_model.dart';
import '../widgets/shared_widgets.dart';

class ProjectDetailScreen extends StatelessWidget {
  final RepoModel repo;
  const ProjectDetailScreen({super.key, required this.repo});

  static const _accentColors = [
    AppColors.accent,
    AppColors.accentRed,
    AppColors.accentBlue,
  ];

  Color get _color => _accentColors[repo.colorIndex % _accentColors.length];

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          SliverToBoxAdapter(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 240,
      pinned: true,
      backgroundColor: AppColors.bg,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.arrow_back_ios_new,
              color: AppColors.textPrimary, size: 16),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _color.withOpacity(0.15),
                AppColors.bg,
              ],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Concentric rings
              ..._buildRings(),
              // Center icon
              Text(repo.icon, style: const TextStyle(fontSize: 40)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildRings() {
    return [40.0, 80.0, 120.0, 160.0].asMap().entries.map((e) {
      final opacity = 0.5 - (e.key * 0.1);
      return Container(
        width: e.value,
        height: e.value,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _color.withOpacity(opacity.clamp(0.05, 0.5))),
        ),
      );
    }).toList();
  }

  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + badges
          Row(
            children: [
              Expanded(
                child: Text(
                  repo.displayName,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (repo.hasLiveUrl)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.accent.withOpacity(0.3)),
                  ),
                  child: const Text(
                    'LIVE',
                    style: TextStyle(
                        fontSize: 9,
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            repo.fullName,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 20),

          // Metrics
          Row(
            children: [
              StatBox(
                value: '${repo.stargazersCount}',
                label: 'Stars',
                valueColor: const Color(0xFFFFB347),
              ),
              const SizedBox(width: 10),
              StatBox(value: '${repo.forksCount}', label: 'Forks'),
              const SizedBox(width: 10),
              StatBox(value: '${repo.watchersCount}', label: 'Watchers'),
            ],
          ),
          const SizedBox(height: 24),

          // Description
          if (repo.description != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: AppColors.border.withOpacity(0.3)),
              ),
              child: Text(
                repo.description!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                  height: 1.7,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Details row
          const SizedBox(height: 10),
          _buildDetailRow(
              Icons.code, 'Language', repo.language ?? 'N/A'),
          _buildDetailRow(
              Icons.update, 'Last Updated', repo.timeAgo),
          _buildDetailRow(
              Icons.calendar_today,
              'Created',
              '${repo.createdAt.day}/${repo.createdAt.month}/${repo.createdAt.year}'),
          _buildDetailRow(Icons.lock_open, 'Visibility',
              repo.isPrivate ? 'Private' : 'Public'),

          // Topics
          if (repo.topics.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              '// Topics',
              style: TextStyle(
                  fontSize: 9, color: AppColors.accent, letterSpacing: 2),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: repo.topics
                  .map((t) => TagChip(label: t, color: _color))
                  .toList(),
            ),
          ],

          const SizedBox(height: 32),

          // Action buttons
          AccentButton(
            label: 'VIEW ON GITHUB',
            icon: Icons.open_in_new,
            onTap: () => _launchUrl(repo.htmlUrl),
          ),
          if (repo.hasLiveUrl) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _launchUrl(repo.homepage!),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.accentBlue.withOpacity(0.3)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'OPEN LIVE DEMO',
                      style: TextStyle(
                        color: AppColors.accentBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        letterSpacing: 2,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.launch,
                        color: AppColors.accentBlue, size: 16),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
                fontSize: 11,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}