import 'package:flutter_frontend/core/network/api_constants.dart';
import 'package:flutter_frontend/core/network/dio_client.dart';

class ModeratorRemoteDataSource {
  final DioClient _dioClient = DioClient();

  Future<Map<String, dynamic>> addMovie(Map<String, dynamic> movieData) async {
    final response = await _dioClient.post(
      ApiConstants.adminMovies,
      data: movieData,
    );
    return response.data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getFlaggedReviews() async {
    final response = await _dioClient.get(ApiConstants.adminFlaggedReviews);
    final data = response.data['data'];
    if (data is List) return data;
    return [];
  }

  Future<void> flagReview(String reviewId, String reason, {String? note}) async {
    await _dioClient.post('${ApiConstants.adminReviews}/$reviewId/flag');
  }

  Future<void> submitReviewReport(String reviewId, String reason, {String? description}) async {
    await _dioClient.post(
      '/reviews/$reviewId/report',
      data: {
        'reason': reason,
        if (description != null && description.isNotEmpty) 'description': description,
      },
    );
  }

  Future<void> flagUser(String userId, {String? reason}) async {
    await _dioClient.post(
      '${ApiConstants.moderatorFlagUser}/$userId/flag',
      data: {'reason': reason ?? 'Flagged by moderator'},
    );
  }

  Future<void> unflagUser(String userId) async {
    await _dioClient.put('${ApiConstants.moderatorFlagUser}/$userId/unflag');
  }

  Future<List<dynamic>> getFlaggedUsers() async {
    final response = await _dioClient.get(ApiConstants.moderatorFlaggedUsers);
    final data = response.data['data'];
    if (data is List) return data;
    return [];
  }
}
