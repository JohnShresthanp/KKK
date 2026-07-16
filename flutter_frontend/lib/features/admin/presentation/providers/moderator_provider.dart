import 'package:flutter/foundation.dart';
import 'package:flutter_frontend/features/admin/data/repository/moderator_repository_impl.dart';
import 'package:flutter_frontend/shared/models/admin_models.dart';

class ModeratorProvider extends ChangeNotifier {
  final ModeratorRepositoryImpl _repository = ModeratorRepositoryImpl();

  List<FlaggedReviewModel> _flaggedReviews = [];
  List<Map<String, dynamic>> _flaggedUsers = [];
  bool _isLoading = false;
  String? _error;

  List<FlaggedReviewModel> get flaggedReviews => _flaggedReviews;
  List<Map<String, dynamic>> get flaggedUsers => _flaggedUsers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> addMovie(Map<String, dynamic> movieData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.addMovie(movieData);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add movie';
      _isLoading = false;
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

  Future<bool> flagReview(String reviewId, String reason, {String? note}) async {
    try {
      await _repository.flagReview(reviewId, reason, note: note);
      return true;
    } catch (e) {
      _error = 'Failed to flag review';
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

  Future<bool> flagUser(String userId, {String? reason}) async {
    try {
      await _repository.flagUser(userId, reason: reason);
      return true;
    } catch (e) {
      _error = 'Failed to flag user';
      notifyListeners();
      return false;
    }
  }

  Future<void> loadFlaggedUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _repository.getFlaggedUsers();
      _flaggedUsers = data.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      _error = 'Failed to load flagged users';
    }
    _isLoading = false;
    notifyListeners();
  }
}
