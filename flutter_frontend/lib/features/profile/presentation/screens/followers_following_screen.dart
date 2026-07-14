import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/utils/helpers.dart';
import 'package:flutter_frontend/core/network/dio_client.dart';
import 'package:flutter_frontend/core/network/api_constants.dart';

class FollowersFollowingScreen extends StatefulWidget {
  final String username;
  final bool showFollowers;

  const FollowersFollowingScreen({
    super.key,
    required this.username,
    this.showFollowers = true,
  });

  @override
  State<FollowersFollowingScreen> createState() => _FollowersFollowingScreenState();
}

class _FollowersFollowingScreenState extends State<FollowersFollowingScreen> {
  final DioClient _dioClient = DioClient();
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final endpoint = widget.showFollowers
          ? '${ApiConstants.userProfile}${widget.username}/followers'
          : '${ApiConstants.userProfile}${widget.username}/following';
      final response = await _dioClient.get(endpoint, queryParameters: {'page': 1});
      final data = response.data['data'];
      final List<dynamic> items = data is Map ? (data['data'] ?? []) : (data ?? []);
      setState(() {
        _users = items.cast<Map<String, dynamic>>();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          widget.showFollowers ? 'Followers' : 'Following',
          style: TextStyle(color: AppColors.textPrimaryFor(context)),
        ),
        backgroundColor: AppColors.background,
        iconTheme: IconThemeData(color: AppColors.textPrimaryFor(context)),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_error!, style: TextStyle(color: AppColors.textSecondaryFor(context))),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: _loadUsers, child: Text('Retry')),
                    ],
                  ),
                )
              : _users.isEmpty
                  ? Center(
                      child: Text(
                        widget.showFollowers ? 'No followers yet' : 'Not following anyone yet',
                        style: TextStyle(color: AppColors.textSecondaryFor(context)),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _users.length,
                      itemBuilder: (context, index) {
                        final user = _users[index];
                        return _buildUserTile(user);
                      },
                    ),
    );
  }

  Widget _buildUserTile(Map<String, dynamic> user) {
    final username = user['username'] as String? ?? '';
    final avatarUrl = user['avatarUrl'] as String? ?? user['avatar_url'] as String?;

    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: GestureDetector(
        onTap: () => context.push('/profile/$username'),
        child: CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.surfaceFor(context),
          backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
              ? CachedNetworkImageProvider(getImageUrl(avatarUrl, size: 'w200'))
              : null,
          child: (avatarUrl == null || avatarUrl.isEmpty)
              ? Text(
                  username.isNotEmpty ? username[0].toUpperCase() : '?',
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                )
              : null,
        ),
      ),
      title: GestureDetector(
        onTap: () => context.push('/profile/$username'),
        child: Text(
          username,
          style: TextStyle(
            color: AppColors.textPrimaryFor(context),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      onTap: () => context.push('/profile/$username'),
    );
  }
}
