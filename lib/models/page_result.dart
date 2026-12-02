import 'anime.dart';

/// Container for a paginated list of Anime items from the Kitsu API.
class PageResult {
  final List<Anime> items;
  final bool hasNext;
  final int? totalCount;

  const PageResult({
    required this.items,
    required this.hasNext,
    this.totalCount,
  });

  /// Factory constructor to safely parse paginated data and skip individual malformed items.
  factory PageResult.fromJson(Map<String, dynamic> json) {
    final items = <Anime>[];
    final data = json['data'];

    if (data is List) {
      for (final item in data) {
        if (item is Map<String, dynamic>) {
          try {
            items.add(Anime.fromJson(item));
          } catch (_) {
            // One broken item must never break the page
          }
        }
      }
    }

    final links = json['links'] as Map<String, dynamic>?;
    final hasNext = links != null && links['next'] != null;

    final meta = json['meta'] as Map<String, dynamic>?;
    final totalCount = (meta?['count'] as num?)?.toInt();

    return PageResult(
      items: items,
      hasNext: hasNext,
      totalCount: totalCount,
    );
  }
}
