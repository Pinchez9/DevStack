import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/repo_model.dart';
import '../core/theme.dart';

class GitHubService {
  static const String _baseUrl = 'https://api.github.com';
  static const String _username = 'Pinchez9';

  // Optional: add your GitHub token for higher rate limits (60 → 5000 req/hr)
  // Store in .env in production — never commit a real token!
  static const String? _token = null; // e.g. 'ghp_yourTokenHere'

  Map<String, String> get _headers => {
        'Accept': 'application/vnd.github+json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  /// Fetch all public repos, sorted by last updated
  Future<List<RepoModel>> fetchRepos() async {
    final uri = Uri.parse(
        '$_baseUrl/users/$_username/repos?sort=updated&per_page=30&type=public');

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      final repos = data.map((e) => RepoModel.fromJson(e)).toList();

      // Filter out forks unless starred
      return repos.where((r) => !r.fork || r.stargazersCount > 0).toList();
    } else if (response.statusCode == 403) {
      throw Exception('GitHub API rate limit exceeded. Add a token to increase limits.');
    } else if (response.statusCode == 404) {
      throw Exception('GitHub user "$_username" not found.');
    } else {
      throw Exception('Failed to load repos: ${response.statusCode}');
    }
  }

  /// Fetch user profile info
  Future<Map<String, dynamic>> fetchProfile() async {
    final uri = Uri.parse('$_baseUrl/users/$_username');
    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load profile: ${response.statusCode}');
    }
  }

  /// Fetch repos filtered by a topic (e.g. 'portfolio', 'featured')
  Future<List<RepoModel>> fetchReposByTopic(String topic) async {
    final uri = Uri.parse(
        '$_baseUrl/search/repositories?q=user:$_username+topic:$topic&sort=updated');

    final response = await http.get(uri, headers: {
      ..._headers,
      'Accept': 'application/vnd.github.mercy-preview+json',
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List items = data['items'] ?? [];
      return items.map((e) => RepoModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to search repos: ${response.statusCode}');
    }
  }

  /// Get unique languages from a list of repos
  List<String> extractLanguages(List<RepoModel> repos) {
    final langs = repos
        .where((r) => r.language != null)
        .map((r) => r.language!)
        .toSet()
        .toList();
    langs.sort();
    return ['All', ...langs];
  }
}