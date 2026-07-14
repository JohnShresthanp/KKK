import 'package:flutter/material.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/utils/helpers.dart';
import 'package:flutter_frontend/shared/models/movie_model.dart';

class MovieInfoSection extends StatelessWidget {
  final MovieModel movie;

  const MovieInfoSection({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          movie.title,
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.star, color: AppColors.ratingStar, size: 20),
            const SizedBox(width: 4),
            Text(
              formatRating(movie.voteAverage),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 4),
            Text(
              '(${formatVoteCount(movie.voteCount)})',
              style: TextStyle(color: AppColors.textSecondaryFor(context)),
            ),
            const SizedBox(width: 16),
            if (movie.releaseDate != null)
              Text(
                movie.releaseDate!.substring(0, 4),
                style: TextStyle(color: AppColors.textSecondaryFor(context)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (movie.genres.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: movie.genres.map((genre) {
              return Chip(
                labelPadding: EdgeInsets.zero,
                label: Text(genre, style: const TextStyle(fontSize: 12)),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              );
            }).toList(),
          ),
        const SizedBox(height: 24),
        Text(
          'Overview',
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 8),
        Text(
          movie.overview ?? 'No overview available.',
          style: TextStyle(
            color: AppColors.textSecondaryFor(context),
            height: 1.5,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
