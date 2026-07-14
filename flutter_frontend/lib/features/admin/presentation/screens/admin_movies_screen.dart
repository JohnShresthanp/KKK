import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/admin_provider.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/admin_search_bar.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/filter_bar.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/confirmation_dialog.dart';
import 'package:flutter_frontend/shared/models/movie_model.dart';

class AdminMoviesScreen extends StatefulWidget {
  const AdminMoviesScreen({super.key});

  @override
  State<AdminMoviesScreen> createState() => _AdminMoviesScreenState();
}

class _AdminMoviesScreenState extends State<AdminMoviesScreen> {
  final AdminProvider _provider = AdminProvider();
  final _searchController = TextEditingController();
  String _selectedGenre = 'All';

  static const List<String> _genres = [
    'All', 'Action', 'Comedy', 'Drama', 'Horror', 'Sci-Fi', 'Thriller', 'Romance', 'Animation',
  ];

  @override
  void initState() {
    super.initState();
    _provider.addListener(_onProviderUpdate);
    _provider.loadMovies();
  }

  void _onProviderUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderUpdate);
    _provider.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    final genre = _selectedGenre == 'All' ? null : _selectedGenre;
    _provider.loadMovies(search: query, genre: genre);
  }

  void _onGenreFilter(String genre) {
    setState(() => _selectedGenre = genre);
    _provider.loadMovies(
      search: _searchController.text,
      genre: genre == 'All' ? null : genre,
    );
  }

  Future<void> _deleteMovie(MovieModel movie) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Delete Movie',
      message: 'Are you sure you want to delete "${movie.title}"? This cannot be undone.',
      confirmText: 'Delete',
    );
    if (confirmed) await _provider.deleteMovie(movie.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Movie Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => context.push('/admin/add_movie'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: AdminSearchBar(
              controller: _searchController,
              hintText: 'Search movies...',
              onChanged: _onSearch,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FilterBar(
              options: _genres,
              selected: _selectedGenre,
              onSelected: _onGenreFilter,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _provider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _provider.movies.isEmpty
                    ? Center(
                        child: Text('No movies found', style: TextStyle(color: AppColors.textSecondaryFor(context))),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _provider.loadMovies(),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _provider.movies.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) => _buildMovieCard(_provider.movies[index]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovieCard(MovieModel movie) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 50,
              height: 75,
              child: movie.posterUrl != null && movie.posterUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: movie.posterUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Container(color: AppColors.surfaceFor(context)),
                      errorWidget: (_, _, _) => Container(
                        color: AppColors.surfaceFor(context),
                        child: Icon(Icons.movie, color: AppColors.textHintFor(context), size: 20),
                      ),
                    )
                  : Container(
                      color: AppColors.surfaceFor(context),
                      child: Icon(Icons.movie, color: AppColors.textHintFor(context), size: 20),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  style: TextStyle(
                    color: AppColors.textPrimaryFor(context),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                if (movie.releaseDate != null)
                  Text(
                    movie.releaseDate!,
                    style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 12),
                  ),
                SizedBox(height: 4),
                if (movie.genres.isNotEmpty)
                  Text(
                    movie.genres.take(3).join(', '),
                    style: TextStyle(color: AppColors.textHintFor(context), fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: AppColors.textSecondaryFor(context), size: 20),
            color: AppColors.surfaceFor(context),
            onSelected: (value) {
              if (value == 'edit') {
                context.push('/admin/edit_movie/${movie.id}');
              } else if (value == 'delete') {
                _deleteMovie(movie);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'edit', child: Text('Edit', style: TextStyle(color: AppColors.textPrimaryFor(context)))),
              const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.error))),
            ],
          ),
        ],
      ),
    );
  }
}
