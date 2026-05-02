import 'package:flutter/foundation.dart';
import '../models/repo_model.dart';
import '../services/github_service.dart';

enum FetchState { idle, loading, loaded, error }

class ReposProvider extends ChangeNotifier {
  final GitHubService _service = GitHubService();

  List<RepoModel> _allRepos = [];
  List<RepoModel> _filteredRepos = [];
  List<String> _languages = ['All'];
  String _selectedLanguage = 'All';
  String _searchQuery = '';
  FetchState _state = FetchState.idle;
  String _errorMessage = '';
  Map<String, dynamic> _profile = {};

  // Getters
  List<RepoModel> get repos => _filteredRepos;
  List<RepoModel> get allRepos => _allRepos;
  List<String> get languages => _languages;
  String get selectedLanguage => _selectedLanguage;
  String get searchQuery => _searchQuery;
  FetchState get state => _state;
  String get errorMessage => _errorMessage;
  Map<String, dynamic> get profile => _profile;
  bool get isLoading => _state == FetchState.loading;
  bool get hasError => _state == FetchState.error;
  bool get isLoaded => _state == FetchState.loaded;

  int get totalStars =>
      _allRepos.fold(0, (sum, r) => sum + r.stargazersCount);

  int get totalForks =>
      _allRepos.fold(0, (sum, r) => sum + r.forksCount);

  Future<void> fetchRepos() async {
    if (_state == FetchState.loading) return;
    _state = FetchState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.fetchRepos(),
        _service.fetchProfile(),
      ]);

      _allRepos = results[0] as List<RepoModel>;
      _profile = results[1] as Map<String, dynamic>;
      _languages = _service.extractLanguages(_allRepos);
      _applyFilters();
      _state = FetchState.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _state = FetchState.error;
    }

    notifyListeners();
  }

  void setLanguageFilter(String language) {
    _selectedLanguage = language;
    _applyFilters();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredRepos = _allRepos.where((repo) {
      final matchesLang = _selectedLanguage == 'All' ||
          repo.language == _selectedLanguage;

      final matchesSearch = _searchQuery.isEmpty ||
          repo.name.toLowerCase().contains(_searchQuery) ||
          (repo.description?.toLowerCase().contains(_searchQuery) ?? false) ||
          repo.topics.any((t) => t.toLowerCase().contains(_searchQuery));

      return matchesLang && matchesSearch;
    }).toList();
  }

  Future<void> refresh() async {
    _allRepos = [];
    _filteredRepos = [];
    _state = FetchState.idle;
    notifyListeners();
    await fetchRepos();
  }
}