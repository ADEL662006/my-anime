import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'router.dart';
import 'services/auth_service.dart';
import 'services/favourites_service.dart';
import 'services/theme_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final authService = AuthService(prefs);
  final favouritesService = FavouritesService(prefs, authService);
  final themeService = ThemeService(prefs);

  runApp(MyApp(
    authService: authService,
    favouritesService: favouritesService,
    themeService: themeService,
  ));
}

class MyApp extends StatelessWidget {
  final AuthService authService;
  final FavouritesService favouritesService;
  final ThemeService themeService;

  const MyApp({
    super.key,
    required this.authService,
    required this.favouritesService,
    required this.themeService,
  });

  @override
  Widget build(BuildContext context) {
    final router = createRouter(
      authService,
      favouritesService,
      themeService,
    );

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeService.mode,
      builder: (context, currentMode, child) {
        return MaterialApp.router(
          title: 'MyAnime',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentMode,
          routerConfig: router,
        );
      },
    );
  }
}
