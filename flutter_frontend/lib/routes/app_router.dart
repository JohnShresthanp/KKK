import 'dart:convert' as json_lib;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/core/auth_state.dart';
import 'package:flutter_frontend/core/storage/secure_storage.dart';
import 'package:flutter_frontend/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter_frontend/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:flutter_frontend/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:flutter_frontend/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:flutter_frontend/features/auth/presentation/screens/genre_selection_screen.dart';
import 'package:flutter_frontend/features/home/presentation/screens/home_screen.dart';
import 'package:flutter_frontend/features/home/presentation/screens/main_shell.dart';
import 'package:flutter_frontend/features/movies/presentation/screens/movie_detail_screen.dart';
import 'package:flutter_frontend/features/movies/presentation/screens/person_detail_screen.dart';
import 'package:flutter_frontend/features/search/presentation/screens/search_screen.dart';
import 'package:flutter_frontend/features/feed/presentation/screens/feed_screen.dart';
import 'package:flutter_frontend/features/feed/presentation/screens/discover_screen.dart';
import 'package:flutter_frontend/features/lists/presentation/screens/list_detail_screen.dart';
import 'package:flutter_frontend/features/lists/presentation/screens/user_lists_screen.dart';
import 'package:flutter_frontend/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter_frontend/features/profile/presentation/screens/followers_following_screen.dart';
import 'package:flutter_frontend/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter_frontend/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:flutter_frontend/features/admin/presentation/screens/admin_users_screen.dart';
import 'package:flutter_frontend/features/admin/presentation/screens/admin_reviews_screen.dart';
import 'package:flutter_frontend/features/admin/presentation/screens/admin_reports_screen.dart';
import 'package:flutter_frontend/features/admin/presentation/screens/admin_flagged_users_screen.dart';
import 'package:flutter_frontend/features/admin/presentation/screens/admin_movies_screen.dart';
import 'package:flutter_frontend/features/admin/presentation/screens/admin_add_movie_screen.dart';
import 'package:flutter_frontend/features/admin/presentation/screens/admin_edit_movie_screen.dart';
import 'package:flutter_frontend/features/moderator/presentation/screens/moderator_dashboard_screen.dart';
import 'package:flutter_frontend/features/moderator/presentation/screens/moderator_add_movie_screen.dart';
import 'package:flutter_frontend/features/moderator/presentation/screens/moderator_flagged_reviews_screen.dart';
import 'package:flutter_frontend/features/moderator/presentation/screens/moderator_flagged_users_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

final List<String> _authRequiredPaths = [
  '/feed', '/profile', '/settings', '/onboarding',
];

final List<String> _adminPaths = ['/admin'];
final List<String> _moderatorPaths = ['/moderator'];

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  redirect: (context, state) async {
    final isLoggedIn = AuthState.isAuthenticated;
    final location = state.uri.toString();

    if (_authRequiredPaths.any((p) => location == p || location.startsWith('$p/'))) {
      if (!isLoggedIn) return '/login';
    }

    if (location == '/login' && isLoggedIn) return '/home';

    if (_adminPaths.any((p) => location == p || location.startsWith('$p/'))) {
      if (!isLoggedIn) return '/login';
      final storage = SecureStorage();
      final userData = await storage.getUserData();
      if (userData != null) {
        try {
          final data = Map<String, dynamic>.from(
            // ignore: deprecated_member_use
            json_lib.jsonDecode(userData) as Map,
          );
          final role = data['role'] as String? ?? 'user';
          if (role != 'super_admin') return '/home';
        } catch (_) {
          return '/login';
        }
      } else {
        return '/login';
      }
    }

    if (_moderatorPaths.any((p) => location == p || location.startsWith('$p/'))) {
      if (!isLoggedIn) return '/login';
      final storage = SecureStorage();
      final userData = await storage.getUserData();
      if (userData != null) {
        try {
          final data = Map<String, dynamic>.from(
            // ignore: deprecated_member_use
            json_lib.jsonDecode(userData) as Map,
          );
          final role = data['role'] as String? ?? 'user';
          if (role != 'super_admin' && role != 'moderator') return '/home';
        } catch (_) {
          return '/login';
        }
      } else {
        return '/login';
      }
    }

    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/verify-otp',
      name: 'verifyOtp',
      builder: (context, state) {
        final email = state.extra as String? ?? '';
        return OtpVerificationScreen(email: email);
      },
    ),
    GoRoute(
      path: '/forgot-password',
      name: 'forgotPassword',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/reset-password',
      name: 'resetPassword',
      builder: (context, state) {
        final token = state.uri.queryParameters['token'];
        return ResetPasswordScreen(token: token);
      },
    ),
    GoRoute(
      path: '/onboarding/genres',
      name: 'genreSelection',
      builder: (context, state) => const GenreSelectionScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              name: 'home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              name: 'search',
              builder: (context, state) => const SearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/feed',
              name: 'feed',
              builder: (context, state) => const FeedScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/movies/:id',
      name: 'movieDetail',
      builder: (context, state) => MovieDetailScreen(
        movieId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/person/:id',
      name: 'personDetail',
      builder: (context, state) => PersonDetailScreen(
        personId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/lists/:id',
      name: 'listDetail',
      builder: (context, state) => ListDetailScreen(
        listId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/user-lists/:username',
      name: 'userLists',
      builder: (context, state) => UserListsScreen(
        username: state.pathParameters['username']!,
      ),
    ),
    GoRoute(
      path: '/profile/:username',
      name: 'userProfile',
      builder: (context, state) => ProfileScreen(
        username: state.pathParameters['username'],
      ),
    ),
    GoRoute(
      path: '/profile/:username/:type',
      name: 'followersFollowing',
      builder: (context, state) => FollowersFollowingScreen(
        username: state.pathParameters['username']!,
        showFollowers: state.pathParameters['type'] == 'followers',
      ),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/discover',
      name: 'discover',
      builder: (context, state) => const DiscoverScreen(),
    ),
    GoRoute(
      path: '/admin',
      name: 'admin',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/admin/users',
      name: 'adminUsers',
      builder: (context, state) => const AdminUsersScreen(),
    ),
    GoRoute(
      path: '/admin/reviews',
      name: 'adminReviews',
      builder: (context, state) => const AdminReviewsScreen(),
    ),
    GoRoute(
      path: '/admin/reports',
      name: 'adminReports',
      builder: (context, state) => const AdminReportsScreen(),
    ),
    GoRoute(
      path: '/admin/flagged_users',
      name: 'adminFlaggedUsers',
      builder: (context, state) => const AdminFlaggedUsersScreen(),
    ),
    GoRoute(
      path: '/admin/movies',
      name: 'adminMovies',
      builder: (context, state) => const AdminMoviesScreen(),
    ),
    GoRoute(
      path: '/admin/add_movie',
      name: 'adminAddMovie',
      builder: (context, state) => const AdminAddMovieScreen(),
    ),
    GoRoute(
      path: '/admin/edit_movie/:id',
      name: 'adminEditMovie',
      builder: (context, state) => AdminEditMovieScreen(
        movieId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/moderator',
      name: 'moderator',
      builder: (context, state) => const ModeratorDashboardScreen(),
    ),
    GoRoute(
      path: '/moderator/add_movie',
      name: 'moderatorAddMovie',
      builder: (context, state) => const ModeratorAddMovieScreen(),
    ),
    GoRoute(
      path: '/moderator/flagged_reviews',
      name: 'moderatorFlaggedReviews',
      builder: (context, state) => const ModeratorFlaggedReviewsScreen(),
    ),
    GoRoute(
      path: '/moderator/flagged_users',
      name: 'moderatorFlaggedUsers',
      builder: (context, state) => const ModeratorFlaggedUsersScreen(),
    ),
  ],
);
