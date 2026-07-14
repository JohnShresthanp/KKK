import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/profile_theme.dart';

class ProfileHeader extends StatelessWidget {
  final String username;
  final String? avatarUrl;
  final String? bio;
  final bool isOwnProfile;
  final VoidCallback onEditProfile;
  final bool isFollowing;
  final bool isFollowLoading;
  final VoidCallback? onFollowToggle;

  const ProfileHeader({
    super.key,
    required this.username,
    this.avatarUrl,
    this.bio,
    this.isOwnProfile = true,
    required this.onEditProfile,
    this.isFollowing = false,
    this.isFollowLoading = false,
    this.onFollowToggle,
  });

  String? _getFullAvatarUrl() {
    if (avatarUrl == null || avatarUrl!.isEmpty) return null;
    if (avatarUrl!.startsWith('http://') || avatarUrl!.startsWith('https://')) {
      return avatarUrl;
    }
    return 'http://10.0.2.2:3000$avatarUrl';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildAvatar(),
          const SizedBox(height: 12),
          Text(
            username,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: ProfileTheme.primaryText,
            ),
          ),
          if (bio != null && bio!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              bio!,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: ProfileTheme.greyText,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    final fullUrl = _getFullAvatarUrl();
    return Container(
      width: 100,
      height: 100,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: fullUrl != null
            ? CachedNetworkImage(
                imageUrl: fullUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) => _buildFallbackAvatar(),
                errorWidget: (_, __, ___) => _buildFallbackAvatar(),
              )
            : _buildFallbackAvatar(),
      ),
    );
  }

  Widget _buildFallbackAvatar() {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: ProfileTheme.secondarySurface,
      ),
      child: Center(
        child: Text(
          username.isNotEmpty ? username[0].toUpperCase() : '?',
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: ProfileTheme.accentGreen,
          ),
        ),
      ),
    );
  }

}
