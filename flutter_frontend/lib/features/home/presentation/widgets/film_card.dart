import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/utils/helpers.dart';
import 'package:flutter_frontend/shared/models/movie_model.dart';

class FilmCard extends StatelessWidget {
  final MovieModel movie;
  final VoidCallback? onTap;

  const FilmCard({super.key, required this.movie, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: AppColors.cardBackground,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              child: CachedNetworkImage(
                imageUrl: getImageUrl(movie.posterPath, size: 'w300'),
                height: 180,
                width: 140,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: AppColors.shimmerBase),
                errorWidget: (_, _, _) => Container(
                  color: AppColors.shimmerBase,
                  height: 180,
                  child: Icon(Icons.movie, color: AppColors.textHintFor(context)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: AppColors.ratingStar),
                      SizedBox(width: 4),
                      Text(
                        formatRating(movie.voteAverage),
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondaryFor(context)),
                      ),
                      SizedBox(width: 8),
                      Text(
                        movie.releaseDate?.substring(0, 4) ?? '',
                        style: TextStyle(fontSize: 12, color: AppColors.textHintFor(context)),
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
}
