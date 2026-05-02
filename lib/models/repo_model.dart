class RepoModel {
  final int id;
  final String name;
  final String fullName;
  final String? description;
  final String htmlUrl;
  final String? homepage;
  final String? language;
  final int stargazersCount;
  final int forksCount;
  final int watchersCount;
  final List<String> topics;
  final bool fork;
  final bool isPrivate;
  final DateTime updatedAt;
  final DateTime createdAt;

  RepoModel({
    required this.id,
    required this.name,
    required this.fullName,
    this.description,
    required this.htmlUrl,
    this.homepage,
    this.language,
    required this.stargazersCount,
    required this.forksCount,
    required this.watchersCount,
    required this.topics,
    required this.fork,
    required this.isPrivate,
    required this.updatedAt,
    required this.createdAt,
  });

  factory RepoModel.fromJson(Map<String, dynamic> json) {
    return RepoModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      fullName: json['full_name'] ?? '',
      description: json['description'],
      htmlUrl: json['html_url'] ?? '',
      homepage: json['homepage'],
      language: json['language'],
      stargazersCount: json['stargazers_count'] ?? 0,
      forksCount: json['forks_count'] ?? 0,
      watchersCount: json['watchers_count'] ?? 0,
      topics: List<String>.from(json['topics'] ?? []),
      fork: json['fork'] ?? false,
      isPrivate: json['private'] ?? false,
      updatedAt: DateTime.parse(
          json['updated_at'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  /// Display-friendly repo name: underscores → spaces, capitalize
  String get displayName {
    return name
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .split(' ')
        .map((w) => w.isNotEmpty
            ? '${w[0].toUpperCase()}${w.substring(1)}'
            : w)
        .join(' ');
  }

  /// Returns an emoji icon based on language or topics
  String get icon {
    if (topics.contains('flutter') || language == 'Dart') return '💙';
    if (language == 'Python') return '🐍';
    if (language == 'JavaScript' || language == 'TypeScript') return '🟨';
    if (language == 'Kotlin' || language == 'Java') return '🤖';
    if (language == 'Swift') return '🍎';
    if (topics.contains('web') || language == 'HTML') return '🌐';
    if (topics.contains('api') || topics.contains('backend')) return '⚙️';
    if (topics.contains('ml') || topics.contains('ai')) return '🧠';
    return '📦';
  }
  /// Accent color index based on language
  int get colorIndex {
    if (language == 'Dart') return 0; // accent green
    if (language == 'Python') return 1; // blue
    if (language == 'JavaScript' || language == 'TypeScript') return 2; // red
    return (id % 3);
  }

  bool get hasLiveUrl =>
      homepage != null && homepage!.isNotEmpty && homepage!.startsWith('http');

  String get timeAgo {
    final diff = DateTime.now().difference(updatedAt);
    if (diff.inDays > 365) return '${(diff.inDays / 365).floor()}y ago';
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()}mo ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    return 'just now';
  }
}