class Anime {
  final String id;
  final String title;
  final String? averageRating;
  final int? episodeCount;
  final String? synopsis;
  final String? posterImage;
  final String? coverImage;
  final String? status;
  final String? startDate;

  const Anime({
    required this.id,
    required this.title,
    this.averageRating,
    this.episodeCount,
    this.synopsis,
    this.posterImage,
    this.coverImage,
    this.status,
    this.startDate,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final attributes = json['attributes'] as Map<String, dynamic>?;

    final title = attributes?['canonicalTitle']?.toString() ?? 'Untitled';
    final averageRating = attributes?['averageRating']?.toString();

    final rawEpisodeCount = attributes?['episodeCount'];
    final int? episodeCount = (rawEpisodeCount is num)
        ? rawEpisodeCount.toInt()
        : int.tryParse(rawEpisodeCount?.toString() ?? '');

    final synopsis = attributes?['synopsis']?.toString() ??
        attributes?['description']?.toString();

    final status = attributes?['status']?.toString();
    final startDate = attributes?['startDate']?.toString();

    String? extractImageUrl(dynamic imageMap) {
      if (imageMap is Map<String, dynamic>) {
        final url = imageMap['small']?.toString() ??
            imageMap['medium']?.toString() ??
            imageMap['large']?.toString() ??
            imageMap['original']?.toString() ??
            imageMap['tiny']?.toString();
        if (url != null && url.isNotEmpty) {
          return url;
        }
      }
      return null;
    }

    final posterImage = extractImageUrl(attributes?['posterImage']);
    final coverImage = extractImageUrl(attributes?['coverImage']);

    return Anime(
      id: id,
      title: title,
      averageRating: averageRating,
      episodeCount: episodeCount,
      synopsis: synopsis,
      posterImage: posterImage,
      coverImage: coverImage,
      status: status,
      startDate: startDate,
    );
  }

  String get displayRating =>
      (averageRating != null && averageRating!.trim().isNotEmpty)
          ? averageRating!
          : 'N/A';

  String get displaySynopsis =>
      (synopsis != null && synopsis!.trim().isNotEmpty)
          ? synopsis!
          : 'No description';
}
