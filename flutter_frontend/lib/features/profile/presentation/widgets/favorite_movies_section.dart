import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/profile_models.dart';
import '../theme/profile_theme.dart';
import 'movie_poster_card.dart';

class FavoriteMoviesSection extends StatelessWidget {
  final String title;
  final List<ProfileMovie> movies;
  final bool showAll;
  final List<ProfileMovie>? allMovies;

  const FavoriteMoviesSection({
    super.key,
    this.title = 'FAVORITE FILMS',
    required this.movies,
    this.showAll = false,
    this.allMovies,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ProfileTheme.pagePadding,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '♡ $title',
                style: ProfileTheme.sectionTitle(context),
              ),
              if (showAll && allMovies != null && allMovies!.isNotEmpty)
                GestureDetector(
                  onTap: () => _showAllMovies(context),
                  child: Text(
                    'ALL',
                    style: ProfileTheme.sectionTitle(context).copyWith(
                      color: ProfileTheme.accentGold,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: ProfileTheme.pagePadding,
            ),
            itemCount: movies.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final movie = movies[index];
              return MoviePosterCard(
                posterUrl: movie.posterUrl,
                onTap: () {
                  if (movie.id.isNotEmpty) {
                    context.push('/movies/${movie.id}');
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _showAllMovies(BuildContext context) {
    if (allMovies == null || allMovies!.isEmpty) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ProfileTheme.background(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ProfileTheme.greyText(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: ProfileTheme.sectionTitle(context).copyWith(fontSize: 16),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: ProfileTheme.greyText(context)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: ProfileTheme.pagePadding),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.55,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: allMovies!.length,
                itemBuilder: (context, index) {
                  final movie = allMovies![index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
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
                            color: ProfileTheme.primaryText(context),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
