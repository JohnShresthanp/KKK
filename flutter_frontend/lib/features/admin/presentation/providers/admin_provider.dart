import 'package:flutter/foundation.dart';
import 'package:flutter_frontend/features/admin/data/repository/admin_repository_impl.dart';
import 'package:flutter_frontend/shared/models/admin_models.dart';
import 'package:flutter_frontend/shared/models/movie_model.dart';

class AdminProvider extends ChangeNotifier {
  final AdminRepositoryImpl _repository = AdminRepositoryImpl();

  AdminDashboardStats _stats = const AdminDashboardStats();
  List<AdminUserModel> _users = [];
  List<MovieModel> _movies = [];
  List<FlaggedReviewModel> _flaggedReviews = [];
  List<ReviewReportModel> _reportedReviews = [];
  List<ReviewReportModel> _reviewReports = [];

  bool _isLoading = false;
  String? _error;
  int _usersPage = 1;
  int _moviesPage = 1;
  int _reportsPage = 1;

  AdminDashboardStats get stats => _stats;
  List<AdminUserModel> get users => _users;
  List<MovieModel> get movies => _movies;
  List<FlaggedReviewModel> get flaggedReviews => _flaggedReviews;
  List<ReviewReportModel> get reportedReviews => _reportedReviews;
  List<ReviewReportModel> get reviewReports => _reviewReports;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMoreUsers => _users.length >= _usersPage * 20;
  bool get hasMoreMovies => _movies.length >= _moviesPage * 20;
  bool get hasMoreReports => _reviewReports.length >= _reportsPage * 20;

  void resetPages() {
    _usersPage = 1;
    _moviesPage = 1;
    _reportsPage = 1;
  }

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _repository.getDashboard();
      _stats = AdminDashboardStats.fromJson(data);
    } catch (e) {
      _error = 'Failed to load dashboard';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadUsers({String? search, String? role, bool append = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _repository.getUsers(page: _usersPage, search: search, role: role);
      final newUsers = data.map((e) => AdminUserModel.fromJson(e as Map<String, dynamic>)).toList();
      _users = append ? [..._users, ...newUsers] : newUsers;
    } catch (e) {
      _error = 'Failed to load users';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMoreUsers({String? search, String? role}) async {
    _usersPage++;
    await loadUsers(search: search, role: role, append: true);
  }

  Future<bool> promoteUser(String userId, String newRole) async {
    try {
      await _repository.promoteUser(userId, newRole);
      await loadUsers();
      return true;
    } catch (e) {
      _error = 'Failed to promote user';
      notifyListeners();
      return false;
    }
  }

  Future<bool> banUser(String userId) async {
    try {
      await _repository.banUser(userId);
      await loadUsers();
      return true;
    } catch (e) {
      _error = 'Failed to ban user';
      notifyListeners();
      return false;
    }
  }

  Future<bool> unbanUser(String userId) async {
    try {
      await _repository.unbanUser(userId);
      await loadUsers();
      return true;
    } catch (e) {
      _error = 'Failed to unban user';
      notifyListeners();
      return false;
    }
  }

  Future<bool> unflagUser(String userId) async {
    try {
      await _repository.unflagUser(userId);
      return true;
    } catch (e) {
      _error = 'Failed to unflag user';
      notifyListeners();
      return false;
    }
  }

  Future<List<dynamic>> getFlaggedUsers() async {
    try {
      return await _repository.getFlaggedUsers();
    } catch (e) {
      _error = 'Failed to load flagged users';
      return [];
    }
  }

  Future<void> loadMovies({String? search, String? genre, bool append = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _repository.getMovies(page: _moviesPage, search: search, genre: genre);
      final newMovies = data.map((e) => MovieModel.fromJson(e as Map<String, dynamic>)).toList();
      _movies = append ? [..._movies, ...newMovies] : newMovies;
    } catch (e) {
      _error = 'Failed to load movies';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMoreMovies({String? search, String? genre}) async {
    _moviesPage++;
    await loadMovies(search: search, genre: genre, append: true);
  }

  Future<bool> addMovie(Map<String, dynamic> movieData) async {
    try {
      await _repository.addMovie(movieData);
      await loadMovies();
      return true;
    } catch (e) {
      _error = 'Failed to add movie';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateMovie(String movieId, Map<String, dynamic> movieData) async {
    try {
      await _repository.updateMovie(movieId, movieData);
      await loadMovies();
      return true;
    } catch (e) {
      _error = 'Failed to update movie';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteMovie(String movieId) async {
    try {
      await _repository.deleteMovie(movieId);
      await loadMovies();
      return true;
    } catch (e) {
      _error = 'Failed to delete movie';
      notifyListeners();
      return false;
    }
  }

  Future<void> loadFlaggedReviews() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _repository.getFlaggedReviews();
      _flaggedReviews = data.map((e) => FlaggedReviewModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      _error = 'Failed to load flagged reviews';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> approveReview(String reviewId) async {
    try {
      await _repository.approveReview(reviewId);
      _flaggedReviews = _flaggedReviews.where((r) => r.reviewId != reviewId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to approve review';
      notifyListeners();
      return false;
    }
  }

  Future<bool> dismissFlag(String reviewId) async {
    try {
      await _repository.dismissFlag(reviewId);
      _flaggedReviews = _flaggedReviews.where((r) => r.reviewId != reviewId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to dismiss flag';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteReview(String reviewId) async {
    try {
      await _repository.deleteReview(reviewId);
      _flaggedReviews = _flaggedReviews.where((r) => r.reviewId != reviewId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete review';
      notifyListeners();
      return false;
    }
  }

  Future<void> loadReportedReviews() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _repository.getReportedReviews();
      _reportedReviews = data.map((e) => ReviewReportModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      _error = 'Failed to load reported reviews';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> keepReview(String reviewId) async {
    try {
      await _repository.keepReview(reviewId);
      _reportedReviews = _reportedReviews.where((r) => r.reviewId != reviewId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to keep review';
      notifyListeners();
      return false;
    }
  }

  Future<bool> warnUser(String userId) async {
    try {
      await _repository.warnUser(userId);
      return true;
    } catch (e) {
      _error = 'Failed to warn user';
      notifyListeners();
      return false;
    }
  }

  Future<void> loadReviewReports({String? status, String? reason, bool append = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _repository.getReviewReports(
        page: _reportsPage,
        limit: 20,
        status: status,
        reason: reason,
      );
      final reportsData = result['data'] as List<dynamic>? ?? [];
      final parsed = reportsData.map((e) => ReviewReportModel.fromAdminJson(e as Map<String, dynamic>)).toList();
      _reviewReports = append ? [..._reviewReports, ...parsed] : parsed;
    } catch (e) {
      _error = 'Failed to load review reports';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMoreReviewReports({String? status, String? reason}) async {
    _reportsPage++;
    await loadReviewReports(status: status, reason: reason, append: true);
  }

  Future<bool> updateReportStatus(String reportId, String status) async {
    try {
      await _repository.updateReportStatus(reportId, status);
      _reviewReports = _reviewReports.where((r) => r.reportId != reportId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update report status';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteReviewFromReport(String reportId) async {
    try {
      await _repository.deleteReviewFromReport(reportId);
      _reviewReports = _reviewReports.where((r) => r.reportId != reportId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete review';
      notifyListeners();
      return false;
    }
  }

  Future<bool> submitReviewReport(String reviewId, String reason, {String? description}) async {
    try {
      await _repository.submitReviewReport(reviewId, reason, description: description);
      return true;
    } catch (e) {
      _error = 'Failed to submit report';
      notifyListeners();
      return false;
    }
  }
}
