import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/utils/error_handler.dart';
import 'package:flutter_frontend/core/storage/secure_storage.dart';
import 'package:flutter_frontend/core/widgets/loading_indicator.dart';
import 'package:flutter_frontend/core/services/profile_refresh_service.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/moderator_provider.dart';
import 'package:flutter_frontend/features/profile/data/repository/profile_repository_impl.dart';
import 'package:flutter_frontend/features/reviews/data/repository/review_repository_impl.dart';
import 'package:flutter_frontend/features/lists/data/repository/list_repository_impl.dart';
import 'package:flutter_frontend/shared/models/review_model.dart';
import 'package:flutter_frontend/shared/models/user_model.dart';
import '../models/profile_models.dart';
import '../theme/profile_theme.dart';
import '../widgets/profile_header.dart';
import '../widgets/stats_row.dart';
import '../widgets/profile_tabs.dart';
import '../widgets/favorite_movies_section.dart';
import '../widgets/recent_reviews_section.dart';
import '../widgets/movie_poster_card.dart';

class ProfileScreen extends StatefulWidget {
  final String? username;

  const ProfileScreen({super.key, this.username});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileRepositoryImpl _repository = ProfileRepositoryImpl();
  final ReviewRepositoryImpl _reviewRepository = ReviewRepositoryImpl();
  final ListRepositoryImpl _listRepository = ListRepositoryImpl();
  UserModel? _user;
  bool _isLoading = true;
  String? _error;
  List<ReviewModel> _reviews = [];
  int _selectedTab = 0;
  bool _isFollowing = false;
  bool _followLoading = false;
  List<ProfileMovie> _watchlistMovies = [];
  bool _watchlistLoading = false;
  List<dynamic> _customLists = [];
  bool _listsLoading = false;
  List<dynamic> _systemLists = [];
  bool _isModerator = false;
  final bool _isUserFlagged = false;

  @override
  void initState() {
    super.initState();
    _checkModerator();
    _loadProfile();
    // Listen for refresh triggers from other screens (reviews, likes, watchlist)
    ProfileRefreshService.instance.refreshTrigger.addListener(_onRefreshTrigger);
  }

  @override
  void dispose() {
    ProfileRefreshService.instance.refreshTrigger.removeListener(_onRefreshTrigger);
    super.dispose();
  }

  void _onRefreshTrigger() {
    if (mounted) {
      _loadProfile();
    }
  }

  Future<void> _checkModerator() async {
    final storage = SecureStorage();
    final userData = await storage.getUserData();
    if (userData == null) return;
    final data = jsonDecode(userData) as Map<String, dynamic>;
    final role = data['role'] as String? ?? 'user';
    setState(() {
      _isModerator = role == 'moderator' || role == 'admin' || role == 'super_admin';
    });
  }

  Future<void> _loadProfile() async {
    _isLoading = true;
    setState(() {});
    try {
      _user = await _repository.getProfile(widget.username);
      _isFollowing = _user?.isFollowing ?? false;
      if (widget.username != null) {
        _reviews = await _reviewRepository.getUserReviews(widget.username!);
      } else {
        _reviews = await _reviewRepository.getUserReviews(_user!.username);
      }
      await _loadWatchlist();
      await _loadCustomLists();
    } catch (e) {
      _error = extractErrorMessage(e);
    }
    _isLoading = false;
    if (mounted) setState(() {});
  }

  Future<void> _loadWatchlist() async {
    _watchlistLoading = true;
    try {
      final lists = await _listRepository.getLists();
      final watchlist = lists.where((l) => l.isSystem && l.name == 'Watchlist').toList();
      if (watchlist.isNotEmpty) {
        final detail = await _listRepository.getListDetail(watchlist.first.id);
        if (detail.movies != null) {
          _watchlistMovies = detail.movies!
              .map((m) => ProfileMovie(
                    id: m.id,
                    title: m.title,
                    posterUrl: m.posterPath ?? '',
                    rating: 0,
                    review: '',
                  ))
              .toList();
        }
      }
    } catch (_) {}
    _watchlistLoading = false;
  }

  Future<void> _loadCustomLists() async {
    _listsLoading = true;
    try {
      final lists = await _listRepository.getLists();
      _systemLists = lists.where((l) => l.isSystem).toList();
      _customLists = lists.where((l) => !l.isSystem).toList();
    } catch (_) {}
    _listsLoading = false;
  }

  Future<void> _toggleFollow() async {
    if (_followLoading || _user == null) return;
    final wasFollowing = _isFollowing;
    final originalUser = _user!;
    final originalCount = _user!.followerCount;
    setState(() => _followLoading = true);
    try {
      if (_isFollowing) {
        await _repository.unfollowUser(_user!.username);
        _isFollowing = false;
        _user = UserModel(
          id: originalUser.id,
          username: originalUser.username,
          email: originalUser.email,
          displayName: originalUser.displayName,
          avatarUrl: originalUser.avatarUrl,
          bio: originalUser.bio,
          role: originalUser.role,
          isVerified: originalUser.isVerified,
          isFollowing: false,
          followerCount: (originalCount - 1).clamp(0, 999999),
          followingCount: originalUser.followingCount,
          reviewCount: originalUser.reviewCount,
          listCount: originalUser.listCount,
          likedMovies: originalUser.likedMovies,
          watchedMovies: originalUser.watchedMovies,
          createdAt: originalUser.createdAt,
        );
      } else {
        await _repository.followUser(_user!.username);
        _isFollowing = true;
        _user = UserModel(
          id: originalUser.id,
          username: originalUser.username,
          email: originalUser.email,
          displayName: originalUser.displayName,
          avatarUrl: originalUser.avatarUrl,
          bio: originalUser.bio,
          role: originalUser.role,
          isVerified: originalUser.isVerified,
          isFollowing: true,
          followerCount: originalCount + 1,
          followingCount: originalUser.followingCount,
          reviewCount: originalUser.reviewCount,
          listCount: originalUser.listCount,
          likedMovies: originalUser.likedMovies,
          watchedMovies: originalUser.watchedMovies,
          createdAt: originalUser.createdAt,
        );
      }
    } catch (_) {
      _isFollowing = wasFollowing;
      _user = originalUser;
    }
    _followLoading = false;
    if (mounted) setState(() {});
  }

  Future<void> _flagUser() async {
    if (_user == null) return;

    final reasonController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).dialogBackgroundColor,
        title: Text('Flag User', style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color)),
        content: TextField(
          controller: reasonController,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
          decoration: InputDecoration(
            hintText: 'Reason for flagging...',
            hintStyle: TextStyle(color: AppColors.textHintFor(context)),
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Flag', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (result == true) {
      final moderatorProvider = ModeratorProvider();
      final success = await moderatorProvider.flagUser(
        _user!.id.toString(),
        reason: reasonController.text.isNotEmpty ? reasonController.text : 'Flagged by moderator',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'User flagged successfully' : 'Failed to flag user'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  List<ProfileMovie> _getFavoriteMovies() {
    if (_user?.likedMovies != null && _user!.likedMovies.isNotEmpty) {
      return _user!.likedMovies
          .map((m) => ProfileMovie(
                id: m.id,
                title: m.title,
                posterUrl: m.posterUrl ?? '',
                rating: 0,
                review: '',
              ))
          .toList();
    }
    return [];
  }

  List<ProfileMovie> _getWatchedMovies() {
    if (_user?.watchedMovies != null && _user!.watchedMovies.isNotEmpty) {
      return _user!.watchedMovies
          .map((m) => ProfileMovie(
                id: m.id,
                title: m.title,
                posterUrl: m.posterUrl ?? '',
                rating: 0,
                review: '',
              ))
          .toList();
    }
    return [];
  }

  List<ProfileMovie> _getRecentReviews() {
    return _reviews
        .take(3)
        .map((r) => ProfileMovie(
              id: r.movieId,
              title: r.movieTitle ?? 'Movie',
              posterUrl: r.moviePoster ?? '',
              rating: r.rating.toDouble(),
              review: r.content,
            ))
        .toList();
  }

  void _showCreateListDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).dialogBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(24.0),
        title: Text('Create New List', style: TextStyle(
          color: Theme.of(context).textTheme.titleLarge?.color,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        )),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
          decoration: InputDecoration(
            hintText: 'List name',
            hintStyle: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            filled: true,
            fillColor: Theme.of(context).inputDecorationTheme.fillColor,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Theme.of(context).dividerTheme.color ?? Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
            ),
          ),
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (value) async {
            if (value.trim().isNotEmpty) {
              Navigator.pop(ctx);
              await _createList(value.trim());
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(ctx);
                await _createList(controller.text.trim());
              }
            },
            child: const Text('Create', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Future<void> _createList(String name) async {
    try {
      final newList = await _listRepository.createList(name, null, false);
      setState(() => _customLists.insert(0, newList));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('List "$name" created'), backgroundColor: AppColors.primary),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractErrorMessage(e)), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0: // PROFILE
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeader(
              username: _user?.username ?? '',
              avatarUrl: _user?.avatarUrl,
              bio: _user?.bio,
              isOwnProfile: widget.username == null,
              onEditProfile: () async {
                await context.push('/settings');
                _loadProfile();
              },
              isFollowing: _isFollowing,
              isFollowLoading: _followLoading,
              onFollowToggle: _toggleFollow,
            ),
            const SizedBox(height: 12),
            StatsRow(
              films: _user?.reviewCount ?? 0,
              following: _user?.followingCount ?? 0,
              followers: _user?.followerCount ?? 0,
              reviews: _user?.reviewCount ?? 0,
              onFollowingTap: () {
                final username = _user?.username;
                if (username != null) {
                  context.push('/profile/$username/following');
                }
              },
              onFollowersTap: () {
                final username = _user?.username;
                if (username != null) {
                  context.push('/profile/$username/followers');
                }
              },
            ),
            const SizedBox(height: 24),
            if (_getFavoriteMovies().isNotEmpty) ...[
              FavoriteMoviesSection(
                title: 'FAVORITE FILMS',
                movies: _getFavoriteMovies(),
                showAll: true,
                allMovies: _getFavoriteMovies(),
              ),
              const SizedBox(height: 24),
            ],
            RecentReviewsSection(
              reviews: _getRecentReviews(),
              allReviews: _reviews
                  .map((r) => ProfileMovie(
                        id: r.movieId,
                        title: r.movieTitle ?? 'Movie',
                        posterUrl: r.moviePoster ?? '',
                        rating: r.rating.toDouble(),
                        review: r.content,
                      ))
                  .toList(),
              onViewAll: () {},
            ),
          ],
        );
      case 1: // DIARY
        return _buildDiaryView();
      case 2: // LISTS
        return _buildListsView();
      case 3: // WATCHLIST
        return _buildWatchlistGrid();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildWatchedFilmsGrid() {
    final watched = _getWatchedMovies();
    final liked = _getFavoriteMovies();
    final allMovies = [...watched, ...liked];
    if (allMovies.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Text(
            'No watched films yet',
            style: TextStyle(color: AppColors.textSecondaryFor(context)),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ProfileTheme.pagePadding),
          child: Text(
            'ALL WATCHED FILMS',
            style: ProfileTheme.sectionTitle(context),
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: ProfileTheme.pagePadding),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.55,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemCount: allMovies.length,
          itemBuilder: (context, index) {
            final movie = allMovies[index];
            return GestureDetector(
              onTap: () {
                if (movie.id.isNotEmpty) {
                  context.push('/movies/${movie.id}');
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: MoviePosterCard(
                      posterUrl: movie.posterUrl,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textPrimaryFor(context),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildListsView() {
    if (_listsLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: CircularProgressIndicator(),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ProfileTheme.pagePadding),
          child: GestureDetector(
            onTap: _showCreateListDialog,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Create new list',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_customLists.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'No custom lists yet',
                style: TextStyle(color: AppColors.textSecondaryFor(context)),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: ProfileTheme.pagePadding),
            itemCount: _customLists.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final list = _customLists[index];
              return GestureDetector(
                onTap: () => context.push('/lists/${list.id}'),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceFor(context),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.list,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              list.name,
                              style: TextStyle(
                                color: AppColors.textPrimaryFor(context),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${list.movieCount} movies',
                              style: TextStyle(
                                color: AppColors.textSecondaryFor(context),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: AppColors.textSecondaryFor(context),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildWatchlistGrid() {
    if (_watchlistLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (_watchlistMovies.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Text(
            'No movies in watchlist',
            style: TextStyle(color: AppColors.textSecondaryFor(context)),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ProfileTheme.pagePadding),
          child: Text(
            'MY WATCHLIST',
            style: ProfileTheme.sectionTitle(context),
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: ProfileTheme.pagePadding),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.55,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemCount: _watchlistMovies.length,
          itemBuilder: (context, index) {
            final movie = _watchlistMovies[index];
            return GestureDetector(
              onTap: () {
                if (movie.id.isNotEmpty) {
                  context.push('/movies/${movie.id}');
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: MoviePosterCard(
                      posterUrl: movie.posterUrl,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textPrimaryFor(context),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDiaryView() {
    if (_reviews.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Text(
            'No diary entries yet',
            style: TextStyle(color: AppColors.textSecondaryFor(context)),
          ),
        ),
      );
    }

    final sortedReviews = List<ReviewModel>.from(_reviews)
      ..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));

    final grouped = <String, List<ReviewModel>>{};
    for (final review in sortedReviews) {
      final date = review.createdAt;
      if (date != null) {
        final key = '${_monthName(date.month)} ${date.year}';
        grouped.putIfAbsent(key, () => []).add(review);
      } else {
        grouped.putIfAbsent('Unknown', () => []).add(review);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ProfileTheme.pagePadding),
          child: Text(
            'DIARY',
            style: ProfileTheme.sectionTitle(context),
          ),
        ),
        const SizedBox(height: 12),
        ...grouped.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: ProfileTheme.pagePadding, vertical: 10),
                color: AppColors.surfaceFor(context),
                child: Text(
                  entry.key.toUpperCase(),
                  style: TextStyle(
                    color: AppColors.textSecondaryFor(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ),
              ...entry.value.map((review) => _buildDiaryEntry(review)),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildDiaryEntry(ReviewModel review) {
    final date = review.createdAt;
    final day = date?.day ?? 0;
    final stars = review.rating.round();

    return GestureDetector(
      onTap: () => context.push('/movies/${review.movieId}'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: ProfileTheme.pagePadding, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Center(
                child: Text(
                  '$day',
                  style: TextStyle(
                    color: AppColors.textPrimaryFor(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                review.moviePoster ?? '',
                width: 40,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 40,
                  height: 56,
                  color: AppColors.shimmerBase,
                  child: Icon(Icons.movie, size: 16, color: AppColors.textHintFor(context)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.movieTitle ?? 'Movie',
                    style: TextStyle(
                      color: AppColors.textPrimaryFor(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      ...List.generate(5, (i) {
                        return Icon(
                          i < stars ? Icons.star : Icons.star_border,
                          color: AppColors.ratingStar,
                          size: 14,
                        );
                      }),
                      SizedBox(width: 4),
                      Icon(
                        review.isLiked ? Icons.favorite : Icons.favorite_border,
                        color: review.isLiked ? AppColors.error : AppColors.textSecondaryFor(context),
                        size: 14,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month];
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                if (widget.username != null)
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: ProfileTheme.primaryText(context)),
                    onPressed: () => context.pop(),
                  )
                else
                  const SizedBox(width: 48),
                const Spacer(),
                Text(
                  _user?.username ?? '',
                  style: TextStyle(
                    color: ProfileTheme.primaryText(context),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (widget.username == null)
                  IconButton(
                    icon: Icon(Icons.settings, color: ProfileTheme.primaryText(context)),
                    onPressed: () async {
                      await context.push('/settings');
                      _loadProfile();
                    },
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isModerator)
                        IconButton(
                          icon: const Icon(Icons.flag_outlined, color: Colors.red, size: 22),
                          onPressed: _flagUser,
                          tooltip: 'Flag user',
                        ),
                      _followLoading
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: ProfileTheme.accentGold),
                              ),
                            )
                          : TextButton(
                              onPressed: _toggleFollow,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: _isFollowing ? ProfileTheme.greyText(context) : ProfileTheme.accentGold,
                                  ),
                                ),
                              ),
                              child: Text(
                                _isFollowing ? 'Following' : 'Follow',
                                style: TextStyle(
                                  color: _isFollowing ? ProfileTheme.primaryText(context) : ProfileTheme.accentGold,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                    ],
                  ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const LoadingIndicator()
                : _error != null
                    ? _buildErrorState()
                    : RefreshIndicator(
                        onRefresh: _loadProfile,
                        color: ProfileTheme.accentGold,
                        backgroundColor: ProfileTheme.secondarySurface(context),
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          slivers: [
                            SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ProfileTabs(
                                    selectedIndex: _selectedTab,
                                    onTabChanged: (index) {
                                      setState(() => _selectedTab = index);
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                  _buildTabContent(),
                                  const SizedBox(height: 32),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: ProfileTheme.greyText(context),
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              _error ?? 'Something went wrong',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: ProfileTheme.secondaryText(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: ProfileTheme.accentGold,
                foregroundColor: ProfileTheme.primaryText(context),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                'Retry',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
