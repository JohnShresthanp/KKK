class AdminDashboardStats {
  final int totalUsers;
  final int totalModerators;
  final int totalAdmins;
  final int totalMovies;
  final int totalReviews;
  final int flaggedReviews;
  final int flaggedUsers;
  final int pendingReports;
  final int recentMovies;

  const AdminDashboardStats({
    this.totalUsers = 0,
    this.totalModerators = 0,
    this.totalAdmins = 0,
    this.totalMovies = 0,
    this.totalReviews = 0,
    this.flaggedReviews = 0,
    this.flaggedUsers = 0,
    this.pendingReports = 0,
    this.recentMovies = 0,
  });

  factory AdminDashboardStats.fromJson(Map<String, dynamic> json) {
    return AdminDashboardStats(
      totalUsers: json['totalUsers'] as int? ?? 0,
      totalModerators: json['totalModerators'] as int? ?? 0,
      totalAdmins: json['totalAdmins'] as int? ?? 0,
      totalMovies: json['totalMovies'] as int? ?? 0,
      totalReviews: json['totalReviews'] as int? ?? 0,
      flaggedReviews: json['flaggedReviews'] as int? ?? 0,
      flaggedUsers: json['flaggedUsers'] as int? ?? 0,
      pendingReports: json['pendingReports'] as int? ?? 0,
      recentMovies: json['recentMovies'] as int? ?? 0,
    );
  }
}

class AdminUserModel {
  final int id;
  final String username;
  final String email;
  final String role;
  final String? avatarUrl;
  final bool isVerified;
  final bool isBanned;
  final bool isFlagged;
  final DateTime? createdAt;

  const AdminUserModel({
    required this.id,
    required this.username,
    required this.email,
    this.role = 'user',
    this.avatarUrl,
    this.isVerified = false,
    this.isBanned = false,
    this.isFlagged = false,
    this.createdAt,
  });

  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    return AdminUserModel(
      id: json['id'] as int,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'user',
      avatarUrl: json['avatarUrl'] as String? ?? json['avatar_url'] as String?,
      isVerified: json['isEmailVerified'] as bool? ?? json['is_email_verified'] as bool? ?? false,
      isBanned: json['isBanned'] as bool? ?? false,
      isFlagged: json['isFlagged'] as bool? ?? false,
      createdAt: _parseDate(json['createdAt'] ?? json['created_at']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value as String);
  }
}

class FlaggedReviewModel {
  final String reviewId;
  final String movieTitle;
  final String movieId;
  final String reviewContent;
  final double rating;
  final String reviewerName;
  final int reviewerId;
  final String? reviewerAvatar;
  final String flagReason;
  final String? flagNote;
  final String? flaggedByName;
  final int? flaggedById;
  final DateTime? flaggedAt;

  const FlaggedReviewModel({
    required this.reviewId,
    required this.movieTitle,
    required this.movieId,
    required this.reviewContent,
    this.rating = 0,
    required this.reviewerName,
    required this.reviewerId,
    this.reviewerAvatar,
    required this.flagReason,
    this.flagNote,
    this.flaggedByName,
    this.flaggedById,
    this.flaggedAt,
  });

  factory FlaggedReviewModel.fromJson(Map<String, dynamic> json) {
    final review = json['review'] as Map<String, dynamic>? ?? json;
    final movie = review['movie'] as Map<String, dynamic>? ?? json['movie'] as Map<String, dynamic>?;
    final author = review['user'] as Map<String, dynamic>? ?? review['author'] as Map<String, dynamic>?;
    final flagger = json['flaggedBy'] as Map<String, dynamic>?;
    return FlaggedReviewModel(
      reviewId: review['id'] as String? ?? json['reviewId'] as String? ?? '',
      movieTitle: movie?['title'] as String? ?? json['movieTitle'] as String? ?? '',
      movieId: review['movieId'] as String? ?? json['movieId'] as String? ?? '',
      reviewContent: review['body'] as String? ?? review['content'] as String? ?? json['reviewContent'] as String? ?? '',
      rating: (review['rating'] as num?)?.toDouble() ?? 0,
      reviewerName: author?['username'] as String? ?? json['reviewerName'] as String? ?? '',
      reviewerId: author?['id'] as int? ?? json['reviewerId'] as int? ?? 0,
      reviewerAvatar: author?['avatar_url'] as String? ?? json['reviewerAvatar'] as String?,
      flagReason: json['reason'] as String? ?? json['flagReason'] as String? ?? '',
      flagNote: json['note'] as String? ?? json['flagNote'] as String?,
      flaggedByName: flagger?['username'] as String? ?? json['flaggedByName'] as String?,
      flaggedById: flagger?['id'] as int? ?? json['flaggedById'] as int?,
      flaggedAt: _parseDate(json['flaggedAt'] ?? json['flagged_at'] ?? json['createdAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value as String);
  }
}

class ReviewReportModel {
  final String reportId;
  final String reviewId;
  final String movieTitle;
  final String movieId;
  final String reviewContent;
  final double rating;
  final String reviewerName;
  final int reviewerId;
  final String? reviewerAvatar;
  final String reportReason;
  final String reporterName;
  final int reporterId;
  final int reportCount;
  final String status;
  final DateTime? reportedAt;

  const ReviewReportModel({
    required this.reportId,
    required this.reviewId,
    required this.movieTitle,
    required this.movieId,
    required this.reviewContent,
    this.rating = 0,
    required this.reviewerName,
    required this.reviewerId,
    this.reviewerAvatar,
    required this.reportReason,
    required this.reporterName,
    required this.reporterId,
    this.reportCount = 1,
    this.status = 'PENDING',
    this.reportedAt,
  });

  factory ReviewReportModel.fromJson(Map<String, dynamic> json) {
    final review = json['review'] as Map<String, dynamic>? ?? json;
    final movie = review['movie'] as Map<String, dynamic>? ?? json['movie'] as Map<String, dynamic>?;
    final author = review['user'] as Map<String, dynamic>? ?? review['author'] as Map<String, dynamic>?;
    final reporter = json['reporter'] as Map<String, dynamic>?;
    return ReviewReportModel(
      reportId: json['id'] as String? ?? json['reportId'] as String? ?? '',
      reviewId: review['id'] as String? ?? json['reviewId'] as String? ?? '',
      movieTitle: movie?['title'] as String? ?? json['movieTitle'] as String? ?? '',
      movieId: review['movieId'] as String? ?? json['movieId'] as String? ?? '',
      reviewContent: review['body'] as String? ?? review['content'] as String? ?? json['reviewContent'] as String? ?? '',
      rating: (review['rating'] as num?)?.toDouble() ?? 0,
      reviewerName: author?['username'] as String? ?? json['reviewerName'] as String? ?? '',
      reviewerId: author?['id'] as int? ?? json['reviewerId'] as int? ?? 0,
      reviewerAvatar: author?['avatar_url'] as String? ?? json['reviewerAvatar'] as String?,
      reportReason: json['reason'] as String? ?? json['reportReason'] as String? ?? '',
      reporterName: reporter?['username'] as String? ?? json['reporterName'] as String? ?? '',
      reporterId: reporter?['id'] as int? ?? json['reporterId'] as int? ?? 0,
      reportCount: json['reportCount'] as int? ?? 1,
      status: json['status'] as String? ?? 'PENDING',
      reportedAt: _parseDate(json['createdAt'] ?? json['reportedAt']),
    );
  }

  factory ReviewReportModel.fromAdminJson(Map<String, dynamic> json) {
    final review = json['review'] as Map<String, dynamic>? ?? {};
    final movie = review['movie'] as Map<String, dynamic>?;
    final author = review['user'] as Map<String, dynamic>?;
    final reporter = json['reporter'] as Map<String, dynamic>?;
    return ReviewReportModel(
      reportId: json['id'] as String? ?? '',
      reviewId: review['id'] as String? ?? json['reviewId'] as String? ?? '',
      movieTitle: movie?['title'] as String? ?? '',
      movieId: review['movieId'] as String? ?? movie?['id'] as String? ?? '',
      reviewContent: review['body'] as String? ?? '',
      rating: (review['rating'] as num?)?.toDouble() ?? 0,
      reviewerName: author?['username'] as String? ?? '',
      reviewerId: author?['id'] as int? ?? 0,
      reviewerAvatar: author?['avatar_url'] as String?,
      reportReason: json['reason'] as String? ?? '',
      reporterName: reporter?['username'] as String? ?? '',
      reporterId: reporter?['id'] as int? ?? 0,
      reportCount: json['reportCount'] as int? ?? 1,
      status: json['status'] as String? ?? 'PENDING',
      reportedAt: _parseDate(json['createdAt'] as String?),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value as String);
  }
}
