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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ProfileTheme.pagePadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAvatar(context),
          const SizedBox(width: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 8, top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    username,
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: ProfileTheme.primaryText(context),
                    ),
                  ),
                  if (bio != null && bio!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      bio!,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        height: 1.4,
                        color: ProfileTheme.greyText(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    final fullUrl = _getFullAvatarUrl();
    return Container(
      width: 72,
      height: 72,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: fullUrl != null
            ? CachedNetworkImage(
                imageUrl: fullUrl,
                fit: BoxFit.cover,
                placeholder: (_, _) => _buildFallbackAvatar(context),
                errorWidget: (_, _, _) => _buildFallbackAvatar(context),
              )
            : _buildFallbackAvatar(context),
      ),
    );
  }

  Widget _buildFallbackAvatar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ProfileTheme.secondarySurface(context),
      ),
      child: Center(
        child: Text(
          username.isNotEmpty ? username[0].toUpperCase() : '?',
          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: ProfileTheme.accentGold,
          ),
        ),
      ),
    );
  }
}
