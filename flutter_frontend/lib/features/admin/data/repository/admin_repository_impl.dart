import 'package:flutter_frontend/features/admin/data/datasource/admin_remote_datasource.dart';

class AdminRepositoryImpl {
  final AdminRemoteDataSource _remoteDataSource = AdminRemoteDataSource();

  Future<Map<String, dynamic>> getDashboard() async {
    return await _remoteDataSource.getDashboard();
  }

  Future<List<dynamic>> getUsers({int page = 1, String? search, String? role}) async {
    return await _remoteDataSource.getUsers(page: page, search: search, role: role);
  }

  Future<Map<String, dynamic>> promoteUser(String userId, String newRole) async {
    return await _remoteDataSource.promoteUser(userId, newRole);
  }

  Future<void> banUser(String userId) async {
    await _remoteDataSource.banUser(userId);
  }

  Future<void> unbanUser(String userId) async {
    await _remoteDataSource.unbanUser(userId);
  }

  Future<List<dynamic>> getMovies({int page = 1, String? search, String? genre}) async {
    return await _remoteDataSource.getMovies(page: page, search: search, genre: genre);
  }

  Future<Map<String, dynamic>> addMovie(Map<String, dynamic> movieData) async {
    return await _remoteDataSource.addMovie(movieData);
  }

  Future<Map<String, dynamic>> updateMovie(String movieId, Map<String, dynamic> movieData) async {
    return await _remoteDataSource.updateMovie(movieId, movieData);
  }

  Future<void> deleteMovie(String movieId) async {
    await _remoteDataSource.deleteMovie(movieId);
  }

  Future<List<dynamic>> getFlaggedReviews() async {
    return await _remoteDataSource.getFlaggedReviews();
  }

  Future<void> approveReview(String reviewId) async {
    await _remoteDataSource.approveReview(reviewId);
  }

  Future<void> dismissFlag(String reviewId) async {
    await _remoteDataSource.dismissFlag(reviewId);
  }

  Future<void> deleteReview(String reviewId) async {
    await _remoteDataSource.deleteReview(reviewId);
  }

  Future<List<dynamic>> getReportedReviews() async {
    return await _remoteDataSource.getReportedReviews();
  }

  Future<void> keepReview(String reviewId) async {
    await _remoteDataSource.keepReview(reviewId);
  }

  Future<void> warnUser(String userId) async {
    await _remoteDataSource.warnUser(userId);
  }

  Future<void> unflagUser(String userId) async {
    await _remoteDataSource.unflagUser(userId);
  }

  Future<List<dynamic>> getFlaggedUsers() async {
    return await _remoteDataSource.getFlaggedUsers();
  }

  Future<Map<String, dynamic>> getReviewReports({int page = 1, int limit = 20, String? status, String? reason, String? movieId, int? reporterId, String sort = 'createdAt', String order = 'desc'}) async {
    return await _remoteDataSource.getReviewReports(page: page, limit: limit, status: status, reason: reason, movieId: movieId, reporterId: reporterId, sort: sort, order: order);
  }

  Future<Map<String, dynamic>> getReviewReportById(String reportId) async {
    return await _remoteDataSource.getReviewReportById(reportId);
  }

  Future<void> updateReportStatus(String reportId, String status) async {
    await _remoteDataSource.updateReportStatus(reportId, status);
  }

  Future<void> deleteReviewFromReport(String reportId) async {
    await _remoteDataSource.deleteReviewFromReport(reportId);
  }

  Future<void> submitReviewReport(String reviewId, String reason, {String? description}) async {
    await _remoteDataSource.submitReviewReport(reviewId, reason, description: description);
  }
}
