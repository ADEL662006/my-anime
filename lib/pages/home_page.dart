import 'dart:async';
import 'package:flutter/material.dart';
import '../models/anime.dart';
import '../services/anime_service.dart';
import '../services/auth_service.dart';
import '../services/favourites_service.dart';
import '../services/theme_service.dart';
import '../widgets/anime_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/error_view.dart';

/// Home page displaying a paginated grid of anime with search capability.
class HomePage extends StatefulWidget {
  final AuthService authService;
  final FavouritesService favouritesService;
  final ThemeService themeService;

  const HomePage({
    super.key,
    required this.authService,
    required this.favouritesService,
    required this.themeService,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  List<Anime> _items = [];
  Set<String> _favouriteIds = {};
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _offset = 0;
  String? _error;

  String _activeSearchQuery = '';
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    // ═════════════════════════════════════════════════════════════
    // PART C INSTRUMENTATION
    // ═════════════════════════════════════════════════════════════
    debugPrint("Home: initState");

    // Load favourites ONCE in initState as specified by Part C instructions
    _favouriteIds = Set<String>.from(widget.favouritesService.getIds());

    _scrollController.addListener(_onScroll);
    _fetchInitialPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      final trimmed = query.trim();
      if (trimmed != _activeSearchQuery) {
        _activeSearchQuery = trimmed;
        _fetchInitialPage();
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _debounceTimer?.cancel();
    if (_activeSearchQuery.isNotEmpty) {
      _activeSearchQuery = '';
      _fetchInitialPage();
    }
  }

  Future<void> _fetchInitialPage() async {
    final currentRequestId = ++_requestId;

    setState(() {
      _isLoading = true;
      _error = null;
      _offset = 0;
      _hasMore = true;
    });

    try {
      final pageResult = await AnimeService.getAnimePage(
        offset: 0,
        limit: 20,
        textQuery: _activeSearchQuery,
      );

      if (!mounted || currentRequestId != _requestId) return;

      setState(() {
        _items = pageResult.items;
        _hasMore = pageResult.hasNext;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted || currentRequestId != _requestId) return;

      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _isLoading || !_hasMore) return;

    final nextOffset = _offset + 20;
    final currentRequestId = _requestId;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final pageResult = await AnimeService.getAnimePage(
        offset: nextOffset,
        limit: 20,
        textQuery: _activeSearchQuery,
      );

      if (!mounted || currentRequestId != _requestId) return;

      setState(() {
        _items.addAll(pageResult.items);
        _offset = nextOffset;
        _hasMore = pageResult.hasNext;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted || currentRequestId != _requestId) return;

      setState(() {
        _isLoadingMore = false;
      });

      // Page 2+ failure: show SnackBar, keep existing items, do NOT advance offset
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: _loadMore,
          ),
        ),
      );
    }
  }

  Future<void> _toggleFavorite(String animeId) async {
    await widget.favouritesService.toggle(animeId);
    if (!mounted) return;

    setState(() {
      if (_favouriteIds.contains(animeId)) {
        _favouriteIds.remove(animeId);
      } else {
        _favouriteIds.add(animeId);
      }
    });
  }

  // ═════════════════════════════════════════════════════════════
  // PART C: OPTIONAL FIX FOR TEST 2 STALE HEART STATE
  // ═════════════════════════════════════════════════════════════
  // If navigating using `await context.push('/fav')`, call this method
  // after popping back to update stale favourite hearts:
  //
  // void _reloadFavourites() {
  //   setState(() {
  //     _favouriteIds = Set<String>.from(widget.favouritesService.getIds());
  //   });
  // }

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
        title: const Text('MyAnime'),
        actions: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: widget.themeService.mode,
            builder: (context, currentMode, child) {
              final isDark = currentMode == ThemeMode.dark ||
                  (currentMode == ThemeMode.system &&
                      MediaQuery.of(context).platformBrightness ==
                          Brightness.dark);
              return IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                tooltip: 'Toggle Theme',
                onPressed: () {
                  widget.themeService.setMode(
                    isDark ? ThemeMode.light : ThemeMode.dark,
                  );
                },
              );
            },
          ),
        ],
      ),
      drawer: AppDrawer(
        authService: widget.authService,
        themeService: widget.themeService,
      ),
      body: Column(
        children: [
          // Search Field
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
          // Main Body
          Expanded(
            child: _buildBody(crossAxisCount),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(int crossAxisCount) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return RefreshIndicator(
        onRefresh: _fetchInitialPage,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.6,
            alignment: Alignment.center,
            child: ErrorView(
              message: _error!,
              onRetry: _fetchInitialPage,
            ),
          ),
        ),
      );
    }

    if (_items.isEmpty) {
      final message = _activeSearchQuery.isNotEmpty
          ? 'No results for "$_activeSearchQuery"'
          : 'No anime found';

      return RefreshIndicator(
        onRefresh: _fetchInitialPage,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.6,
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 64,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchInitialPage,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: 0.65,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final anime = _items[index];
                  final isFav = _favouriteIds.contains(anime.id);
                  return AnimeCard(
                    anime: anime,
                    isFavorite: isFav,
                    onToggleFavorite: () => _toggleFavorite(anime.id),
                  );
                },
                childCount: _items.length,
              ),
            ),
          ),
          if (_isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}
