import 'anime.dart';

class PageResult {
  final List<Anime> items;
  final bool hasNext;
  final int? totalCount;

  const PageResult({
    required this.items,
    required this.hasNext,
    this.totalCount,
  });

  factory PageResult.fromJson(Map<String, dynamic> json) {
    final items = <Anime>[];
    final data = json['data'];

    if (data is List) {
      for (final item in data) {
        if (item is Map<String, dynamic>) {
          try {
            items.add(Anime.fromJson(item));
          } catch (_) {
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
