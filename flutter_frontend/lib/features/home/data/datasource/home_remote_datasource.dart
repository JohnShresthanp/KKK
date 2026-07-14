import 'package:flutter_frontend/core/network/api_constants.dart';
import 'package:flutter_frontend/core/network/dio_client.dart';

class HomeRemoteDataSource {
  final DioClient _dioClient = DioClient();

  Future<List<dynamic>> getPopularMovies() async {
    final response = await _dioClient.get(ApiConstants.popularMovies);
    return (response.data['data'] ?? []) as List<dynamic>;
  }

  Future<List<dynamic>> getNepaliTrending() async {
    final response = await _dioClient.get(ApiConstants.nepaliTrending);
    return (response.data['data'] ?? []) as List<dynamic>;
  }

  Future<List<dynamic>> getNewReleases() async {
    final response = await _dioClient.get(ApiConstants.newReleases);
    return (response.data['data'] ?? []) as List<dynamic>;
  }

  Future<List<dynamic>> getTopRatedMovies() async {
    final response = await _dioClient.get(ApiConstants.topRated);
    return (response.data['data'] ?? []) as List<dynamic>;
  }

  Future<List<dynamic>> getRecommendedMovies() async {
    try {
      final response = await _dioClient.get('/movies/recommended');
      final data = response.data['data'];
      if (data is Map) {
        return (data['movies'] ?? []) as List<dynamic>;
      }
      if (data is List) return data;
      return [];
    } catch (_) {
      return [];
    }
  }
}
