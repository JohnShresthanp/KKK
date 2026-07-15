import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter_frontend/core/auth_state.dart';
import 'package:flutter_frontend/core/theme/app_theme.dart';
import 'package:flutter_frontend/core/providers/theme_provider.dart';
import 'package:flutter_frontend/core/storage/hive_service.dart';
import 'package:flutter_frontend/core/storage/secure_storage.dart';
import 'package:flutter_frontend/core/services/crashlytics_service.dart';
import 'package:flutter_frontend/features/auth/data/repository/auth_repository_impl.dart';
import 'package:flutter_frontend/routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await HiveService.init();
  } catch (_) {}

  try {
    await CrashlyticsService.init();
  } catch (_) {}

  // Handle OAuth deep link (cold start): cine://oauth/callback?token=...&refreshToken=...
  try {
    final initialLink = await AppLinks().getInitialLink();
    if (initialLink != null && initialLink.scheme == 'cine') {
      final token = initialLink.queryParameters['token'];
      final refreshToken = initialLink.queryParameters['refreshToken'];
      if (token != null) {
        final storage = SecureStorage();
        await storage.saveToken(token);
        if (refreshToken != null) await storage.saveRefreshToken(refreshToken);
        AuthState.setAuthenticated(true);
      }
    }
  } catch (_) {}

  final repo = AuthRepositoryImpl();
  final user = await repo.getCurrentUser();
  AuthState.setAuthenticated(user != null);

  runApp(const FilmMosaicApp());
}

class FilmMosaicApp extends StatefulWidget {
  const FilmMosaicApp({super.key});

  @override
  State<FilmMosaicApp> createState() => _FilmMosaicAppState();
}

class _FilmMosaicAppState extends State<FilmMosaicApp> {
  late final AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    // Listen for OAuth deep links (app already running)
    _appLinks = AppLinks();
    _appLinks.uriLinkStream.listen((Uri? uri) async {
      if (uri != null && uri.scheme == 'cine') {
        final token = uri.queryParameters['token'];
        final refreshToken = uri.queryParameters['refreshToken'];
        if (token != null) {
          final storage = SecureStorage();
          await storage.saveToken(token);
          if (refreshToken != null) await storage.saveRefreshToken(refreshToken);
          AuthState.setAuthenticated(true);
          // Reload the app by navigating to home
          if (mounted) {
            appRouter.go('/home');
          }
        }
      }
    }).onError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp.router(
            title: 'FilmMosaic',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
