import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/profile_theme.dart';

class MoviePosterCard extends StatelessWidget {
  final String? posterUrl;
  final bool isPlaceholder;
  final VoidCallback? onTap;

  const MoviePosterCard({
    super.key,
    this.posterUrl,
    this.isPlaceholder = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Hero(
        tag: posterUrl ?? 'placeholder_${DateTime.now().millisecondsSinceEpoch}',
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 140,
          height: 210,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ProfileTheme.borderRadius),
            color: ProfileTheme.secondarySurface,
          ),
          child: isPlaceholder
              ? _buildPlaceholder()
              : _buildPoster(),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1);
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ProfileTheme.borderRadius),
        color: ProfileTheme.secondarySurface,
        border: Border.all(
          color: ProfileTheme.divider,
          width: 1,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.movie_outlined,
          color: ProfileTheme.greyText,
          size: 40,
        ),
      ),
    );
  }

  Widget _buildPoster() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(ProfileTheme.borderRadius),
      child: CachedNetworkImage(
        imageUrl: posterUrl ?? '',
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          color: ProfileTheme.secondarySurface,
          child: const Center(
            child: CircularProgressIndicator(
              color: ProfileTheme.accentGreen,
              strokeWidth: 2,
            ),
          ),
        ),
        errorWidget: (_, __, ___) => _buildPlaceholder(),
      ),
    );
  }
}
