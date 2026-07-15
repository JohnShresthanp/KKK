import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/utils/error_handler.dart';
import 'package:flutter_frontend/core/utils/helpers.dart';
import 'package:flutter_frontend/core/widgets/loading_indicator.dart';
import 'package:flutter_frontend/core/widgets/error_widget.dart';
import 'package:flutter_frontend/core/storage/secure_storage.dart';
import 'package:flutter_frontend/core/services/profile_refresh_service.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/moderator_provider.dart';
import 'package:flutter_frontend/features/lists/data/repository/list_repository_impl.dart';
import 'package:flutter_frontend/shared/models/list_model.dart';
import 'package:flutter_frontend/features/movies/presentation/providers/movie_provider.dart';
import 'package:flutter_frontend/features/movies/presentation/widgets/movie_backdrop.dart';
import 'package:flutter_frontend/features/movies/presentation/widgets/movie_info_section.dart';
import 'package:flutter_frontend/features/movies/presentation/widgets/movie_action_buttons.dart';
import 'package:flutter_frontend/features/movies/presentation/widgets/movie_review_card.dart';
import 'package:flutter_frontend/features/reviews/presentation/providers/review_provider.dart';
import 'package:flutter_frontend/features/reviews/presentation/widgets/review_bottom_sheet.dart';
import 'package:flutter_frontend/features/lists/presentation/widgets/add_to_list_sheet.dart';

class MovieDetailScreen extends StatefulWidget {
  final String movieId;

  const MovieDetailScreen({super.key, required this.movieId});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final MovieProvider _provider = MovieProvider();
  final ReviewProvider _reviewProvider = ReviewProvider();
  final ListRepositoryImpl _listRepository = ListRepositoryImpl();
  final ModeratorProvider _moderatorProvider = ModeratorProvider();
  bool _isLiked = false;
  String? _likedListId;
  bool _likeLoading = false;
  bool _isWatched = false;
  String? _watchedListId;
  bool _watchedLoading = false;
  bool _isInWatchlist = false;
  String? _watchlistId;
  bool _watchlistLoading = false;
  String? _currentUserId;
  bool _isModerator = false;

  @override
  void initState() {
    super.initState();
    _provider.addListener(() {
      if (mounted) setState(() {});
    });
    _reviewProvider.addListener(() {
      if (mounted) setState(() {});
    });
    _provider.loadMovieDetail(widget.movieId);
    _reviewProvider.loadMovieReviews(widget.movieId);
    _loadListStates();
  }

  Future<void> _loadListStates() async {
    final storage = SecureStorage();
    final userData = await storage.getUserData();
    if (userData == null) return;
    try {
      final data = jsonDecode(userData) as Map<String, dynamic>;
      _currentUserId = data['id']?.toString();
      final role = data['role'] as String? ?? 'user';
      _isModerator = role == 'moderator' || role == 'admin' || role == 'super_admin';
      final lists = await _listRepository.getLists();

      final likedList = lists.where((l) => l.isSystem && l.name == 'Liked Movies').toList();
      final watchedList = lists.where((l) => l.isSystem && l.name == 'Watched').toList();
      final watchlist = lists.where((l) => l.isSystem && (l.name == 'Watchlist' || l.name == 'watchlist')).toList();

      final futures = <Future<ListModel>>[];
      if (likedList.isNotEmpty) {
        _likedListId = likedList.first.id;
        futures.add(_listRepository.getListDetail(_likedListId!));
      }
      if (watchedList.isNotEmpty) {
        _watchedListId = watchedList.first.id;
        futures.add(_listRepository.getListDetail(_watchedListId!));
      }
      if (watchlist.isNotEmpty) {
        _watchlistId = watchlist.first.id;
        futures.add(_listRepository.getListDetail(_watchlistId!));
      }

      final details = await Future.wait(futures);

      int idx = 0;
      if (likedList.isNotEmpty && idx < details.length) {
        final detail = details[idx++];
        if (detail.movies != null) {
          _isLiked = detail.movies!.any((m) => m.id == widget.movieId);
        }
      }
      if (watchedList.isNotEmpty && idx < details.length) {
        final detail = details[idx++];
        if (detail.movies != null) {
          _isWatched = detail.movies!.any((m) => m.id == widget.movieId);
        }
      }
      if (watchlist.isNotEmpty && idx < details.length) {
        final detail = details[idx++];
        if (detail.movies != null) {
          _isInWatchlist = detail.movies!.any((m) => m.id == widget.movieId);
        }
      }

      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _toggleLike() async {
    if (_likeLoading) return;
    if (_likedListId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load lists. Try again.'), backgroundColor: AppColors.error),
      );
      await _loadListStates();
      return;
    }
    setState(() => _likeLoading = true);
    try {
      if (_isLiked) {
        await _listRepository.removeMovieFromList(_likedListId!, widget.movieId);
        _isLiked = false;
      } else {
        await _listRepository.addMovieToList(_likedListId!, widget.movieId);
        _isLiked = true;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractErrorMessage(e)), backgroundColor: AppColors.error),
        );
      }
    }
    _likeLoading = false;
    if (mounted) setState(() {});
    ProfileRefreshService.instance.notifyRefresh();
  }

  Future<void> _toggleWatched() async {
    if (_watchedLoading) return;
    if (_watchedListId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load lists. Try again.'), backgroundColor: AppColors.error),
      );
      await _loadListStates();
      return;
    }
    setState(() => _watchedLoading = true);
    try {
      if (_isWatched) {
        await _listRepository.removeMovieFromList(_watchedListId!, widget.movieId);
        _isWatched = false;
      } else {
        await _listRepository.addMovieToList(_watchedListId!, widget.movieId);
        _isWatched = true;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractErrorMessage(e)), backgroundColor: AppColors.error),
        );
      }
    }
    _watchedLoading = false;
    if (mounted) setState(() {});
    ProfileRefreshService.instance.notifyRefresh();
  }

  Future<void> _toggleWatchlist() async {
    if (_watchlistLoading) return;
    if (_watchlistId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load lists. Try again.'), backgroundColor: AppColors.error),
      );
      await _loadListStates();
      return;
    }
    setState(() => _watchlistLoading = true);
    try {
      if (_isInWatchlist) {
        await _listRepository.removeMovieFromList(_watchlistId!, widget.movieId);
        _isInWatchlist = false;
      } else {
        await _listRepository.addMovieToList(_watchlistId!, widget.movieId);
        _isInWatchlist = true;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractErrorMessage(e)), backgroundColor: AppColors.error),
        );
      }
    }
    _watchlistLoading = false;
    if (mounted) setState(() {});
    ProfileRefreshService.instance.notifyRefresh();
  }

  @override
  void dispose() {
    _provider.dispose();
    _reviewProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ));
    return Scaffold(
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_provider.isLoading) {
      return const LoadingIndicator();
    }

    if (_provider.error != null) {
      return AppErrorWidget(
        message: _provider.error!,
        onRetry: () => _provider.loadMovieDetail(widget.movieId),
      );
    }

    final movie = _provider.movie;
    if (movie == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: () async {
        await _provider.loadMovieDetail(widget.movieId);
        await _reviewProvider.loadMovieReviews(widget.movieId);
        await _loadListStates();
      },
      child: CustomScrollView(
        slivers: [
        MovieBackdrop(
          backdropPath: movie.backdropPath,
          title: movie.title,
          onBack: () => context.pop(),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MovieInfoSection(movie: movie),
                const SizedBox(height: 24),
                MovieActionButtons(
                  isWatched: _isWatched,
                  isWatchlist: _isInWatchlist,
                  isLiked: _isLiked,
                  watchedLoading: _watchedLoading,
                  watchlistLoading: _watchlistLoading,
                  likeLoading: _likeLoading,
                  onToggleWatched: _toggleWatched,
                  onToggleWatchlist: _toggleWatchlist,
                  onToggleLike: _toggleLike,
                  onWriteReview: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => ReviewBottomSheet(
                      movieId: widget.movieId,
                      movieTitle: movie.title,
                      provider: _reviewProvider,
                    ),
                  ),
                  onAddToList: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      isScrollControlled: true,
                      builder: (_) => DraggableScrollableSheet(
                        initialChildSize: 0.4,
                        minChildSize: 0.2,
                        maxChildSize: 0.6,
                        builder: (context, scrollController) => AddToListSheet(
                          movieId: widget.movieId,
                          scrollController: scrollController,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text('Reviews', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 12),
                if (_reviewProvider.isLoading)
                  const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
                else if (_reviewProvider.reviews.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No reviews yet. Be the first to review!',
                      style: TextStyle(color: AppColors.textSecondaryFor(context)),
                    ),
                  )
                else
                  ..._reviewProvider.reviews.map((r) => MovieReviewCard(
                    review: r,
                    reviewProvider: _reviewProvider,
                    moderatorProvider: _moderatorProvider,
                    currentUserId: _currentUserId,
                    isModerator: _isModerator,
                    movieId: widget.movieId,
                  )),
                const SizedBox(height: 24),
                if (_provider.similarMovies.isNotEmpty) ...[
                  Text('Similar Movies', style: Theme.of(context).textTheme.displaySmall),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _provider.similarMovies.length,
                      itemBuilder: (context, index) {
                        final similar = _provider.similarMovies[index];
                        return GestureDetector(
                          onTap: () => context.push('/movies/${similar.id}'),
                          child: Container(
                            width: 120,
                            margin: const EdgeInsets.only(right: 8),
                            child: Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(
                                    imageUrl: getImageUrl(similar.posterPath, size: 'w200'),
                                    height: 160,
                                    width: 120,
                                    fit: BoxFit.cover,
                                    placeholder: (_, _) => Container(color: AppColors.shimmerBase),
                                    errorWidget: (_, _, _) => Container(
                                      color: AppColors.shimmerBase,
                                      child: Icon(Icons.movie, color: AppColors.textHintFor(context)),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  similar.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }
}
