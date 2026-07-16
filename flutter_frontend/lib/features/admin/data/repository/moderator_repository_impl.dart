import 'package:flutter_frontend/features/admin/data/datasource/moderator_remote_datasource.dart';

class ModeratorRepositoryImpl {
  final ModeratorRemoteDataSource _remoteDataSource = ModeratorRemoteDataSource();

  Future<Map<String, dynamic>> addMovie(Map<String, dynamic> movieData) async {
    return await _remoteDataSource.addMovie(movieData);
  }

  Future<List<dynamic>> getFlaggedReviews() async {
    return await _remoteDataSource.getFlaggedReviews();
  }

  Future<void> flagReview(String reviewId, String reason, {String? note}) async {
    await _remoteDataSource.flagReview(reviewId, reason, note: note);
  }

  Future<void> flagUser(String userId, {String? reason}) async {
    await _remoteDataSource.flagUser(userId, reason: reason);
  }

  Future<void> unflagUser(String userId) async {
    await _remoteDataSource.unflagUser(userId);
  }

  Future<List<dynamic>> getFlaggedUsers() async {
    return await _remoteDataSource.getFlaggedUsers();
  }

  Future<void> submitReviewReport(String reviewId, String reason, {String? description}) async {
    await _remoteDataSource.submitReviewReport(reviewId, reason, description: description);
  }
}
