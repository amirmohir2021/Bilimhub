import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/video_content.dart';

class VideoContentService {
  static const String storageKey = 'bilimhub_video_contents';

  /// Barcha videolarni mahalliy xotiradan yuklaydi.
  Future<List<VideoContent>> getAllVideos() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(storageKey);

    if (rawData == null || rawData.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(rawData);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(VideoContent.fromMap)
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Faqat nashr qilingan va video manbasi mavjud videolar.
  Future<List<VideoContent>> getPublishedVideos() async {
    final videos = await getAllVideos();

    return videos.where((video) => video.canBePlayed).toList();
  }

  /// ID orqali video qidiradi.
  Future<VideoContent?> getVideoById(String id) async {
    final videos = await getAllVideos();

    for (final video in videos) {
      if (video.id == id) {
        return video;
      }
    }

    return null;
  }

  /// Yangi video qo‘shadi yoki mavjud videoni tahrirlaydi.
  ///
  /// Muhim: video holati ushbu metod orqali o‘zgartirilmaydi.
  /// Holat faqat updateStatus orqali boshqariladi.
  Future<bool> saveVideo(VideoContent video) async {
    if (video.id.trim().isEmpty) {
      return false;
    }

    try {
      final videos = await getAllVideos();
      final index = videos.indexWhere((item) => item.id == video.id);

      late final VideoContent safeVideo;

      if (index == -1) {
        // Yangi videolar doimo qoralama holatida yaratiladi.
        safeVideo = VideoContent.fromMap({
          ...video.toMap(),
          'status': VideoPublicationStatus.draft.name,
          'publishedAt': null,
        });

        videos.add(safeVideo);
      } else {
        final existing = videos[index];

        // Tahrirlashda avvalgi nashr holati saqlanadi.
        safeVideo = VideoContent.fromMap({
          ...video.toMap(),
          'status': existing.status.name,
          'publishedAt': existing.publishedAt?.toIso8601String(),
        });

        videos[index] = safeVideo;
      }

      return await _saveAll(videos);
    } catch (_) {
      return false;
    }
  }

  /// Video ma'lumotlarini o‘chiradi.
  Future<bool> deleteVideo(String id) async {
    try {
      final videos = await getAllVideos();
      final initialLength = videos.length;

      videos.removeWhere((video) => video.id == id);

      if (videos.length == initialLength) {
        return false;
      }

      return await _saveAll(videos);
    } catch (_) {
      return false;
    }
  }

  /// Ruxsat etilgan holat almashinuvlarini tekshiradi.
  bool _canTransition(
    VideoPublicationStatus current,
    VideoPublicationStatus next,
  ) {
    if (current == next) {
      return false;
    }

    switch (current) {
      case VideoPublicationStatus.draft:
        return next == VideoPublicationStatus.review ||
            next == VideoPublicationStatus.archived;

      case VideoPublicationStatus.review:
        return next == VideoPublicationStatus.draft ||
            next == VideoPublicationStatus.approved ||
            next == VideoPublicationStatus.archived;

      case VideoPublicationStatus.approved:
        return next == VideoPublicationStatus.draft ||
            next == VideoPublicationStatus.published ||
            next == VideoPublicationStatus.archived;

      case VideoPublicationStatus.published:
        return next == VideoPublicationStatus.draft ||
            next == VideoPublicationStatus.archived;

      case VideoPublicationStatus.archived:
        return next == VideoPublicationStatus.draft;
    }
  }

  /// Video nashr holatini xavfsiz o‘zgartiradi.
  Future<bool> updateStatus(String id, VideoPublicationStatus status) async {
    try {
      final videos = await getAllVideos();
      final index = videos.indexWhere((video) => video.id == id);

      if (index == -1) {
        return false;
      }

      final currentVideo = videos[index];

      // Ruxsat etilmagan holat almashinuvi bloklanadi.
      if (!_canTransition(currentVideo.status, status)) {
        return false;
      }

      // Nashr qilishdan oldin barcha zarur ma'lumotlar tekshiriladi.
      if (status == VideoPublicationStatus.published) {
        if (!currentVideo.isReadyForReview || !currentVideo.hasVideoSource) {
          return false;
        }
      }

      final updatedMap = currentVideo.toMap();

      updatedMap['status'] = status.name;

      if (status == VideoPublicationStatus.published) {
        updatedMap['publishedAt'] = DateTime.now().toIso8601String();
      } else if (status == VideoPublicationStatus.draft) {
        updatedMap['publishedAt'] = null;
      }

      videos[index] = VideoContent.fromMap(updatedMap);

      return await _saveAll(videos);
    } catch (_) {
      return false;
    }
  }

  /// Tekshiruvdagi videolarni qaytaradi.
  Future<List<VideoContent>> getVideosForReview() async {
    final videos = await getAllVideos();

    return videos
        .where((video) => video.status == VideoPublicationStatus.review)
        .toList();
  }

  /// Barcha videolarni mahalliy xotiraga yozadi.
  Future<bool> _saveAll(List<VideoContent> videos) async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = jsonEncode(videos.map((video) => video.toMap()).toList());

    return prefs.setString(storageKey, encoded);
  }
}
