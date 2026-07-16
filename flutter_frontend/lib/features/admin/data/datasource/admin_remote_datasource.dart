import 'package:flutter_frontend/core/network/api_constants.dart';
import 'package:flutter_frontend/core/network/dio_client.dart';

class AdminRemoteDataSource {
  final DioClient _dioClient = DioClient();

  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _dioClient.get(ApiConstants.adminDashboard);
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<List<dynamic>> getUsers({int page = 1, String? search, String? role}) async {
    final response = await _dioClient.get(
      ApiConstants.adminUsers,
      queryParameters: {
        'page': page,
        if (search != null && search.isNotEmpty) 'search': search,
        if (role != null && role.isNotEmpty) 'role': role,
      },
    );
    final data = response.data['data'];
    if (data is Map) return (data['data'] ?? []) as List<dynamic>;
    if (data is List) return data;
    return [];
  }

  Future<Map<String, dynamic>> promoteUser(String userId, String newRole) async {
    final response = await _dioClient.put(
      '${ApiConstants.adminUsers}/$userId/role',
      data: {'role': newRole},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<void> banUser(String userId) async {
    await _dioClient.delete('${ApiConstants.adminUsers}/$userId');
  }

  Future<void> unbanUser(String userId) async {
    await _dioClient.put('${ApiConstants.adminUsers}/$userId/unban');
  }

  Future<List<dynamic>> getMovies({int page = 1, String? search, String? genre}) async {
    final response = await _dioClient.get(
      ApiConstants.adminMovies,
      queryParameters: {
        'page': page,
        if (search != null && search.isNotEmpty) 'search': search,
        if (genre != null && genre.isNotEmpty) 'genre': genre,
      },
    );
    final data = response.data['data'];
    if (data is Map) return (data['data'] ?? []) as List<dynamic>;
    if (data is List) return data;
    return [];
  }

  Future<Map<String, dynamic>> addMovie(Map<String, dynamic> movieData) async {
    final response = await _dioClient.post(
      ApiConstants.adminMovies,
      data: movieData,
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateMovie(String movieId, Map<String, dynamic> movieData) async {
    final response = await _dioClient.put(
      '${ApiConstants.adminMovies}/$movieId',
      data: movieData,
    );
    return response.data as Map<String, dynamic>;
  }

  Future<void> deleteMovie(String movieId) async {
    await _dioClient.delete('${ApiConstants.adminMovies}/$movieId');
  }

  Future<List<dynamic>> getFlaggedReviews() async {
    final response = await _dioClient.get(ApiConstants.adminFlaggedReviews);
    final data = response.data['data'];
    if (data is List) return data;
    return [];
  }

  Future<void> approveReview(String reviewId) async {
    await _dioClient.put('${ApiConstants.adminReviews}/$reviewId/approve');
  }

  Future<void> dismissFlag(String reviewId) async {
    await _dioClient.put('${ApiConstants.adminReviews}/$reviewId/dismiss');
  }

  Future<void> deleteReview(String reviewId) async {
    await _dioClient.delete('${ApiConstants.adminReviews}/$reviewId');
  }

  Future<List<dynamic>> getReportedReviews() async {
    final response = await _dioClient.get(ApiConstants.adminReports);
    final data = response.data['data'];
    if (data is List) return data;
    return [];
  }

  Future<void> keepReview(String reviewId) async {
    await _dioClient.put('${ApiConstants.adminReviews}/$reviewId/keep');
  }

  Future<void> warnUser(String userId) async {
    await _dioClient.post('${ApiConstants.adminUsers}/$userId/warn');
  }

  Future<void> unflagUser(String userId) async {
    await _dioClient.put('${ApiConstants.adminUsers}/$userId/unflag');
  }

  Future<List<dynamic>> getFlaggedUsers() async {
    final response = await _dioClient.get('${ApiConstants.adminUsers}/flagged');
    final data = response.data['data'];
    if (data is List) return data;
    return [];
  }

  Future<Map<String, dynamic>> getReviewReports({int page = 1, int limit = 20, String? status, String? reason, String? movieId, int? reporterId, String sort = 'createdAt', String order = 'desc'}) async {
    final response = await _dioClient.get(
      ApiConstants.adminReviewReports,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
        if (reason != null) 'reason': reason,
        if (movieId != null) 'movieId': movieId,
        if (reporterId != null) 'reporterId': reporterId,
        'sort': sort,
        'order': order,
      },
    );
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getReviewReportById(String reportId) async {
    final response = await _dioClient.get('${ApiConstants.adminReviewReports}/$reportId');
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<void> updateReportStatus(String reportId, String status) async {
    await _dioClient.patch(
      '${ApiConstants.adminReviewReports}/$reportId/status',
      data: {'status': status},
    );
  }

  Future<void> deleteReviewFromReport(String reportId) async {
    await _dioClient.delete('${ApiConstants.adminReviewReports}/$reportId/review');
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
}
