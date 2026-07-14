import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/profile_models.dart';
import '../theme/profile_theme.dart';

class ReviewCard extends StatelessWidget {
  final ProfileMovie movie;
  final VoidCallback? onTap;

  const ReviewCard({
    super.key,
    required this.movie,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: ProfileTheme.pagePadding,
          vertical: 6,
        ),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ProfileTheme.secondarySurface,
          borderRadius: BorderRadius.circular(ProfileTheme.cardBorderRadius),
          border: Border.all(
            color: ProfileTheme.divider,
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPoster(),
            const SizedBox(width: 12),
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05),
    );
  }

  Widget _buildPoster() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CachedNetworkImage(
        imageUrl: movie.posterUrl,
        width: 60,
        height: 90,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          width: 60,
          height: 90,
          color: ProfileTheme.background,
          child: const Center(
            child: CircularProgressIndicator(
              color: ProfileTheme.accentGreen,
              strokeWidth: 2,
            ),
          ),
        ),
        errorWidget: (_, __, ___) => Container(
          width: 60,
          height: 90,
          color: ProfileTheme.background,
          child: const Icon(
            Icons.movie_outlined,
            color: ProfileTheme.greyText,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          movie.title,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: ProfileTheme.primaryText,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(
              Icons.star,
              color: ProfileTheme.accentGreen,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              '${movie.rating}/5',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ProfileTheme.accentGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          movie.review,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: ProfileTheme.secondaryText,
            height: 1.4,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
