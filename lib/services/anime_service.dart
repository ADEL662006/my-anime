import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../models/anime.dart';
import '../models/page_result.dart';

/// Service responsible for fetching anime data from the Kitsu API using [ApiClient].
class AnimeService {
  static const String _sparseFields =
      'canonicalTitle,averageRating,episodeCount,synopsis,posterImage,coverImage,status,startDate';

  /// Fetches a paginated page of anime with optional text and status filtering.
  static Future<PageResult> getAnimePage({
    int limit = 20,
    int offset = 0,
    String? textQuery,
    String? statusFilter,
  }) async {
    final queryParams = <String, dynamic>{
      'page[limit]': limit,
      'page[offset]': offset,
      'fields[anime]': _sparseFields,
    };

    if (textQuery != null && textQuery.trim().isNotEmpty) {
      queryParams['filter[text]'] = textQuery.trim();
    }

    if (statusFilter != null && statusFilter.trim().isNotEmpty) {
      queryParams['filter[status]'] = statusFilter.trim();
    }

    try {
      final response = await ApiClient.instance.get(
        '/anime',
        queryParameters: queryParams,
      );

      if (response.data is Map<String, dynamic>) {
        return PageResult.fromJson(response.data as Map<String, dynamic>);
      }
      throw const ApiException('Invalid response format from server.');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw const ApiException('Failed to parse anime data.');
    }
  }

  /// Fetches multiple anime items by their unique IDs in a single HTTP request.
  static Future<List<Anime>> getAnimeByIds(List<String> ids) async {
    if (ids.isEmpty) return [];

    final queryParams = <String, dynamic>{
      'filter[id]': ids.join(','),
      'page[limit]': 20,
      'fields[anime]': _sparseFields,
    };

    try {
      final response = await ApiClient.instance.get(
        '/anime',
        queryParameters: queryParams,
      );

      if (response.data is Map<String, dynamic>) {
        final pageResult =
            PageResult.fromJson(response.data as Map<String, dynamic>);
        return pageResult.items;
      }
      throw const ApiException('Invalid response format from server.');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw const ApiException('Failed to parse anime data.');
    }
  }
}
