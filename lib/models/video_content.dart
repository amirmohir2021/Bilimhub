enum VideoSourceType { bilimHub, youtube }

enum VideoPublicationStatus { draft, review, approved, published, archived }

/// Videoning asl tili.
enum VideoLanguage { uz, ru, en }

class VideoContent {
  final String id;

  final String titleUz;
  final String titleRu;
  final String titleEn;

  final String descriptionUz;
  final String descriptionRu;
  final String descriptionEn;

  final String category;
  final String age;
  final int duration;
  final String level;

  /// Videoning asl tili: uz, ru yoki en.
  final VideoLanguage language;

  final VideoSourceType sourceType;
  final String? sourceUrl;
  final String? thumbnailUrl;

  final VideoPublicationStatus status;

  final DateTime createdAt;
  final DateTime? publishedAt;

  const VideoContent({
    required this.id,
    required this.titleUz,
    required this.titleRu,
    required this.titleEn,
    required this.descriptionUz,
    required this.descriptionRu,
    required this.descriptionEn,
    required this.category,
    required this.age,
    required this.duration,
    required this.level,
    this.language = VideoLanguage.uz,
    this.sourceType = VideoSourceType.bilimHub,
    this.sourceUrl,
    this.thumbnailUrl,
    this.status = VideoPublicationStatus.draft,
    required this.createdAt,
    this.publishedAt,
  });

  String title(String language) {
    switch (language) {
      case 'ru':
        return titleRu;
      case 'en':
        return titleEn;
      default:
        return titleUz;
    }
  }

  String description(String language) {
    switch (language) {
      case 'ru':
        return descriptionRu;
      case 'en':
        return descriptionEn;
      default:
        return descriptionUz;
    }
  }

  bool get hasVideoSource {
    final url = sourceUrl?.trim() ?? '';
    return url.isNotEmpty;
  }

  bool get canBePlayed {
    return status == VideoPublicationStatus.published && hasVideoSource;
  }

  bool get isReadyForReview {
    return titleUz.trim().isNotEmpty &&
        descriptionUz.trim().isNotEmpty &&
        category.trim().isNotEmpty &&
        duration > 0;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title_uz': titleUz,
      'title_ru': titleRu,
      'title_en': titleEn,
      'description_uz': descriptionUz,
      'description_ru': descriptionRu,
      'description_en': descriptionEn,
      'category': category,
      'age': age,
      'duration': duration,
      'level': level,
      'language': language.name,
      'sourceType': sourceType.name,
      'sourceUrl': sourceUrl,
      'thumbnailUrl': thumbnailUrl,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'publishedAt': publishedAt?.toIso8601String(),
    };
  }

  factory VideoContent.fromMap(Map<String, dynamic> map) {
    final oldVideoUrl = (map['videoUrl'] ?? '').toString().trim();

    return VideoContent(
      id: (map['id'] ?? '').toString(),
      titleUz: (map['title_uz'] ?? '').toString(),
      titleRu: (map['title_ru'] ?? '').toString(),
      titleEn: (map['title_en'] ?? '').toString(),
      descriptionUz: (map['description_uz'] ?? '').toString(),
      descriptionRu: (map['description_ru'] ?? '').toString(),
      descriptionEn: (map['description_en'] ?? '').toString(),
      category: (map['category'] ?? 'it').toString(),
      age: (map['age'] ?? '9_12').toString(),
      duration: _parseInt(map['duration']),
      level: (map['level'] ?? 'beginner').toString(),
      language: _parseLanguage(map['language']),
      sourceType: _parseSourceType(map['sourceType'], oldVideoUrl),
      sourceUrl: _nullableString(map['sourceUrl'] ?? oldVideoUrl),
      thumbnailUrl: _nullableString(map['thumbnailUrl']),
      status: _parseStatus(map['status']),
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      publishedAt: _parseDate(map['publishedAt']),
    );
  }

  static VideoLanguage _parseLanguage(dynamic value) {
    for (final language in VideoLanguage.values) {
      if (language.name == value) {
        return language;
      }
    }

    // Eski videolar uchun standart til.
    return VideoLanguage.uz;
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String? _nullableString(dynamic value) {
    final result = value?.toString().trim() ?? '';
    return result.isEmpty ? null : result;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static VideoSourceType _parseSourceType(dynamic value, String oldVideoUrl) {
    if (value == 'youtube') return VideoSourceType.youtube;
    if (value == 'bilimHub') return VideoSourceType.bilimHub;

    if (oldVideoUrl.contains('youtube.com') ||
        oldVideoUrl.contains('youtu.be')) {
      return VideoSourceType.youtube;
    }

    return VideoSourceType.bilimHub;
  }

  static VideoPublicationStatus _parseStatus(dynamic value) {
    for (final status in VideoPublicationStatus.values) {
      if (status.name == value) return status;
    }

    return VideoPublicationStatus.published;
  }
}
