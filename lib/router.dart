import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'pages/favourites_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'services/auth_service.dart';
import 'services/favourites_service.dart';
import 'services/theme_service.dart';

/// Configures the application routing using GoRouter with authentication redirect guards.
GoRouter createRouter(
  AuthService authService,
  FavouritesService favouritesService,
  ThemeService themeService,
) {
  return GoRouter(
    initialLocation: '/home',
    redirect: (BuildContext context, GoRouterState state) {
      final isLoggedIn = authService.currentUser != null;
      final isLoggingIn = state.uri.toString() == '/login';

      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }
      if (isLoggedIn && isLoggingIn) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginPage(authService: authService),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => HomePage(
          authService: authService,
          favouritesService: favouritesService,
          themeService: themeService,
        ),
      ),
      GoRoute(
        path: '/fav',
        builder: (context, state) => FavouritesPage(
          authService: authService,
          favouritesService: favouritesService,
          themeService: themeService,
        ),
      ),
    ],
  );
}
