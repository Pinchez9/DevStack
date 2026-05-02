import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/repo_model.dart';
import '../providers/repos_provider.dart';
import '../widgets/shared_widgets.dart';
import 'project_detail_screen.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<ReposProvider>();
      if (!p.isLoaded && !p.isLoading) p.fetchRepos();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReposProvider>();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const SectionTitle(label: 'Portfolio', title: 'Projects'),
                  const Spacer(),
                  if (provider.isLoaded)
                    GestureDetector(
                      onTap: () => provider.refresh(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.border.withOpacity(0.4)),
                        ),
                        child: const Icon(Icons.refresh,
                            color: AppColors.accent, size: 18),
                      ),
                    ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: AppColors.border.withOpacity(0.3)),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 13),
                  onChanged: (v) => provider.setSearchQuery(v),
                  decoration: InputDecoration(
                    hintText: 'Search projects...',
                    hintStyle: const TextStyle(
                        color: AppColors.textMuted, fontSize: 12),
                    prefixIcon: const Icon(Icons.search,
                        color: AppColors.textMuted, size: 18),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              _searchCtrl.clear();
                              provider.clearSearch();
                            },
                            child: const Icon(Icons.close,
                                color: AppColors.textMuted, size: 16),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Language filter tabs
            if (provider.isLoaded && provider.languages.length > 1)
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: provider.languages.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) {
                    final lang = provider.languages[i];
                    final isSelected = provider.selectedLanguage == lang;
                    return GestureDetector(
                      onTap: () => provider.setLanguageFilter(lang),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.accent
                              : AppColors.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accent
                                : AppColors.border.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          lang,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.normal,
                            color: isSelected
                                ? Colors.black
                                : AppColors.textMuted,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 14),

            // Content
            Expanded(
              child: _buildContent(provider),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(ReposProvider provider) {
    if (provider.isLoading) return _buildShimmer();
    if (provider.hasError) {
      return ErrorDisplay(
          message: provider.errorMessage, onRetry: provider.fetchRepos);
    }
    if (provider.repos.isEmpty && provider.isLoaded) {
      return const Center(
        child: Text('No projects found.',
            style: TextStyle(color: AppColors.textMuted)),
      );
    }
    return RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: AppColors.card,
      onRefresh: provider.refresh,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        itemCount: provider.repos.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) {
          return _RepoCard(
            repo: provider.repos[i],
            index: i,
          );
        },
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: 5,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => const ShimmerCard(height: 130),
    );
  }
}

// ─── Repo Card ────────────────────────────────────────────────────────────────
class _RepoCard extends StatelessWidget {
  final RepoModel repo;
  final int index;

  const _RepoCard({required this.repo, required this.index});

  static const _colors = [
    AppColors.accent,
    AppColors.accentRed,
    AppColors.accentBlue,
  ];

  Color get _accentColor => _colors[repo.colorIndex % _colors.length];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ProjectDetailScreen(repo: repo)),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar accent
            Container(
              height: 2,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_accentColor, Colors.transparent],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            Row(
              children: [
                // Icon
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _accentColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(repo.icon,
                        style: const TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    repo.displayName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Live badge
                if (repo.hasLiveUrl)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppColors.accent.withOpacity(0.25)),
                    ),
                    child: const Text(
                      'LIVE',
                      style: TextStyle(
                          fontSize: 8,
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1),
                    ),
                  ),
              ],
            ),

            if (repo.description != null) ...[
              const SizedBox(height: 10),
              Text(
                repo.description!,
                style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    height: 1.6),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            const SizedBox(height: 12),

            // Footer: language + stars + forks + updated
            Row(
              children: [
                if (repo.language != null) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _accentColor,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    repo.language!,
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textMuted),
                  ),
                  const SizedBox(width: 12),
                ],
                const Icon(Icons.star_outline,
                    size: 12, color: AppColors.textMuted),
                const SizedBox(width: 3),
                Text(
                  '${repo.stargazersCount}',
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textMuted),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.fork_right,
                    size: 12, color: AppColors.textMuted),
                const SizedBox(width: 3),
                Text(
                  '${repo.forksCount}',
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textMuted),
                ),
                const Spacer(),
                Text(
                  repo.timeAgo,
                  style: const TextStyle(
                      fontSize: 9, color: AppColors.textMuted),
                ),
              ],
            ),

            // Topics
            if (repo.topics.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: repo.topics
                    .take(4)
                    .map((t) => TagChip(label: t, color: _accentColor))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}