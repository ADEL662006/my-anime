import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/anime.dart';
import '../services/anime_service.dart';
import '../services/auth_service.dart';
import '../services/favourites_service.dart';
import '../services/theme_service.dart';
import '../widgets/anime_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/error_view.dart';

class FavouritesPage extends StatefulWidget {
  final AuthService authService;
  final FavouritesService favouritesService;
  final ThemeService themeService;

  const FavouritesPage({
    super.key,
    required this.authService,
    required this.favouritesService,
    required this.themeService,
  });

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  List<Anime> _favItems = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    debugPrint("Favourites: initState");

    _loadFavourites();
  }

  Future<void> _loadFavourites() async {
    final ids = widget.favouritesService.getIds();

    if (ids.isEmpty) {
      if (!mounted) return;
      setState(() {
        _favItems = [];
        _isLoading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final items = await AnimeService.getAnimeByIds(ids);
      if (!mounted) return;
      setState(() {
        _favItems = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _removeFavourite(String animeId) async {
    await widget.favouritesService.remove(animeId);
    if (!mounted) return;

    setState(() {
      _favItems.removeWhere((item) => item.id == animeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 900
        ? 5
        : screenWidth > 600
        ? 3
        : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favourites'),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Back (pop)',
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
        ],
      ),
      drawer: AppDrawer(
        authService: widget.authService,
        themeService: widget.themeService,
      ),
      body: _buildBody(crossAxisCount),
    );
  }

  Widget _buildBody(int crossAxisCount) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return ErrorView(
        message: _error!,
        onRetry: _loadFavourites,
      );
    }

    if (_favItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No favourites yet',
              style: TextStyle(
                fontSize: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.65,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _favItems.length,
      itemBuilder: (context, index) {
        final anime = _favItems[index];
        return AnimeCard(
          anime: anime,
          isFavorite: true,
          onToggleFavorite: () => _removeFavourite(anime.id),
        );
      },
    );
  }
}