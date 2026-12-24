import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';

class YouTubeVideoSearchResult {
  final String videoId;
  final String title;
  final String description;
  final String channelTitle;
  final DateTime? publishedAt;
  final String? thumbnailUrl;
  final String videoUrl;

  const YouTubeVideoSearchResult({
    required this.videoId,
    required this.title,
    required this.description,
    required this.channelTitle,
    required this.publishedAt,
    required this.thumbnailUrl,
    required this.videoUrl,
  });

  factory YouTubeVideoSearchResult.fromMap(Map<String, dynamic> map) {
    return YouTubeVideoSearchResult(
      videoId: (map['videoId'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      channelTitle: (map['channelTitle'] ?? '').toString(),
      publishedAt: DateTime.tryParse((map['publishedAt'] ?? '').toString()),
      thumbnailUrl: map['thumbnailUrl']?.toString(),
      videoUrl: (map['videoUrl'] ?? '').toString(),
    );
  }
}

class YouTubeVideoSearchResponse {
  final List<YouTubeVideoSearchResult> videos;
  final int totalResults;
  final String? nextPageToken;

  const YouTubeVideoSearchResponse({
    required this.videos,
    required this.totalResults,
    required this.nextPageToken,
  });
}

class YouTubeVideoSearchException implements Exception {
  final String message;

  const YouTubeVideoSearchException(this.message);

  @override
  String toString() => message;
}

class YouTubeVideoSearchService {
  static const Set<String> _supportedLanguages = {'uz', 'ru', 'en'};

  Future<YouTubeVideoSearchResponse> search({
    required String query,
    String language = 'uz',
    int maxResults = 10,
    String? pageToken,
  }) async {
    if (!SupabaseConfig.isConfigured) {
      throw const YouTubeVideoSearchException(
        'Supabase sozlanmagan. Ilovani kerakli parametrlar bilan ishga tushiring.',
      );
    }

    final normalizedQuery = query.trim();

    if (normalizedQuery.length < 2 || normalizedQuery.length > 100) {
      throw const YouTubeVideoSearchException(
        'Qidiruv matni 2–100 belgi oralig‘ida bo‘lishi kerak.',
      );
    }

    if (!_supportedLanguages.contains(language)) {
      throw const YouTubeVideoSearchException(
        'Qidiruv tili noto‘g‘ri tanlangan.',
      );
    }

    if (maxResults < 1 || maxResults > 20) {
      throw const YouTubeVideoSearchException(
        'Bir so‘rovda 1–20 ta natija olish mumkin.',
      );
    }

    final normalizedPageToken = pageToken?.trim();

    if (normalizedPageToken != null && normalizedPageToken.length > 1000) {
      throw const YouTubeVideoSearchException('Sahifalash tokeni noto‘g‘ri.');
    }

    final client = Supabase.instance.client;

    if (client.auth.currentSession == null) {
      throw const YouTubeVideoSearchException(
        'YouTube qidiruvi uchun avval tizimga kirishingiz kerak.',
      );
    }

    try {
      final response = await client.functions.invoke(
        'youtube-video-search',
        body: {
          'query': normalizedQuery,
          'language': language,
          'maxResults': maxResults,
          if (normalizedPageToken != null && normalizedPageToken.isNotEmpty)
            'pageToken': normalizedPageToken,
        },
      );

      final data = response.data;

      if (data is! Map) {
        throw const YouTubeVideoSearchException(
          'Serverdan noto‘g‘ri javob olindi.',
        );
      }

      final payload = Map<String, dynamic>.from(data);

      if (payload['success'] != true) {
        throw YouTubeVideoSearchException(
          (payload['error'] ?? 'YouTube qidiruvida xatolik yuz berdi.')
              .toString(),
        );
      }

      final rawVideos = payload['videos'];

      final videos = rawVideos is List
          ? rawVideos
                .whereType<Map>()
                .map(
                  (item) => YouTubeVideoSearchResult.fromMap(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : <YouTubeVideoSearchResult>[];

      return YouTubeVideoSearchResponse(
        videos: videos,
        totalResults:
            int.tryParse(
              (payload['totalResults'] ?? videos.length).toString(),
            ) ??
            videos.length,
        nextPageToken: payload['nextPageToken']?.toString(),
      );
    } on FunctionException catch (error) {
      final details = error.details;

      if (details is Map && details['error'] != null) {
        throw YouTubeVideoSearchException(details['error'].toString());
      }

      if (error.status == 401) {
        throw const YouTubeVideoSearchException(
          'Sessiya muddati tugagan. Qaytadan tizimga kiring.',
        );
      }

      if (error.status == 403) {
        throw const YouTubeVideoSearchException(
          'YouTube qidiruvi uchun administrator ruxsati talab qilinadi.',
        );
      }

      if (error.status == 504) {
        throw const YouTubeVideoSearchException(
          'YouTube serveri javob berishi uchun vaqt tugadi. Qayta urinib ko‘ring.',
        );
      }

      throw const YouTubeVideoSearchException(
        'YouTube serveriga so‘rov yuborishda xatolik yuz berdi.',
      );
    } on YouTubeVideoSearchException {
      rethrow;
    } catch (_) {
      throw const YouTubeVideoSearchException(
        'YouTube qidiruviga ulanishda xatolik yuz berdi.',
      );
    }
  }
}
