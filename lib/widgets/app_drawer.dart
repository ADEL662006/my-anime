import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';
import '../services/theme_service.dart';

/// Application navigation drawer displaying the current user, theme control, and navigation items.
class AppDrawer extends StatelessWidget {
  final AuthService authService;
  final ThemeService themeService;

  const AppDrawer({
    super.key,
    required this.authService,
    required this.themeService,
  });

  @override
  Widget build(BuildContext context) {
    final username = authService.currentUser ?? 'User';

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(
              username,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            accountEmail: const Text('MyAnime User'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                username.isNotEmpty ? username[0].toUpperCase() : 'U',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () async {
              Navigator.pop(context); // Close drawer

              // ═════════════════════════════════════════════════════════════
              // PART C: NAVIGATION MODES FOR TEST 1 & TEST 2
              // ═════════════════════════════════════════════════════════════
              // Default (Test 1): Use context.go('/home')
              context.go('/home');

              // Alternative (Test 2 with pop):
              // if (GoRouterState.of(context).uri.toString() != '/home') {
              //   context.go('/home');
              // }
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Favourites'),
            onTap: () async {
              Navigator.pop(context); // Close drawer

              // ═════════════════════════════════════════════════════════════
              // PART C: SWITCH BETWEEN context.go AND context.push HERE
              // ═════════════════════════════════════════════════════════════
              // TEST 1 MODE (Default):
              context.go('/fav');

              // TEST 2 MODE (Uncomment line below, comment line above):
              // await context.push('/fav');
            },
          ),
          const Divider(),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme Mode',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: themeService.mode,
                  builder: (context, currentMode, child) {
                    return SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto, size: 16),
                          label: Text('Auto', style: TextStyle(fontSize: 11)),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode, size: 16),
                          label: Text('Light', style: TextStyle(fontSize: 11)),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode, size: 16),
                          label: Text('Dark', style: TextStyle(fontSize: 11)),
                        ),
                      ],
                      selected: {currentMode},
                      onSelectionChanged: (Set<ThemeMode> newSelection) {
                        themeService.setMode(newSelection.first);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: Icon(
              Icons.logout,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              'Logout',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            onTap: () async {
              Navigator.pop(context);
              await authService.logout();
              if (!context.mounted) return;
              context.go('/login');
            },
          ),
        ],
      ),
    );
  }
}
