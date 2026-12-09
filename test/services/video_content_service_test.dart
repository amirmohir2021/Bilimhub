import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bilimhub/models/video_content.dart';
import 'package:bilimhub/services/video_content_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late VideoContentService service;

  VideoContent createVideo({
    String id = 'video-001',
    String? sourceUrl = 'https://example.com/video.mp4',
    VideoPublicationStatus status = VideoPublicationStatus.draft,
    int duration = 600,
    String title = 'Python asoslari',
  }) {
    return VideoContent(
      id: id,
      titleUz: title,
      titleRu: 'Основы Python',
      titleEn: 'Python Basics',
      descriptionUz: 'Python dasturlash tili haqida dars.',
      descriptionRu: 'Урок о языке программирования Python.',
      descriptionEn: 'A lesson about Python programming.',
      category: 'it',
      age: '9_12',
      duration: duration,
      level: 'beginner',
      sourceType: VideoSourceType.bilimHub,
      sourceUrl: sourceUrl,
      status: status,
      createdAt: DateTime(2026, 12, 1),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    service = VideoContentService();
  });

  group('VideoContentService', () {
    test('Boshlang‘ich holatda videolar ro‘yxati bo‘sh', () async {
      final videos = await service.getAllVideos();

      expect(videos, isEmpty);
    });

    test('Yangi video qoralama sifatida saqlanadi', () async {
      final video = createVideo(status: VideoPublicationStatus.published);

      final result = await service.saveVideo(video);
      final saved = await service.getVideoById(video.id);

      expect(result, isTrue);
      expect(saved, isNotNull);
      expect(saved!.status, VideoPublicationStatus.draft);
      expect(saved.publishedAt, isNull);
    });

    test('Video tahrirlanganda holati saqlanadi', () async {
      final video = createVideo();

      await service.saveVideo(video);
      await service.updateStatus(video.id, VideoPublicationStatus.review);

      final editedVideo = createVideo(title: 'Yangilangan Python darsi');

      await service.saveVideo(editedVideo);

      final result = await service.getVideoById(video.id);

      expect(result, isNotNull);
      expect(result!.titleUz, 'Yangilangan Python darsi');
      expect(result.status, VideoPublicationStatus.review);
    });

    test('Qoralama videoni bevosita nashr qilib bo‘lmaydi', () async {
      final video = createVideo();

      await service.saveVideo(video);

      final result = await service.updateStatus(
        video.id,
        VideoPublicationStatus.published,
      );

      expect(result, isFalse);

      final saved = await service.getVideoById(video.id);

      expect(saved!.status, VideoPublicationStatus.draft);
    });

    test('Video tekshiruvdan tasdiqlashgacha va nashrgacha o‘tadi', () async {
      final video = createVideo();

      await service.saveVideo(video);

      final sentForReview = await service.updateStatus(
        video.id,
        VideoPublicationStatus.review,
      );

      final approved = await service.updateStatus(
        video.id,
        VideoPublicationStatus.approved,
      );

      final published = await service.updateStatus(
        video.id,
        VideoPublicationStatus.published,
      );

      expect(sentForReview, isTrue);
      expect(approved, isTrue);
      expect(published, isTrue);

      final saved = await service.getVideoById(video.id);

      expect(saved!.status, VideoPublicationStatus.published);
      expect(saved.publishedAt, isNotNull);
      expect(saved.canBePlayed, isTrue);
    });

    test('Video manbasi bo‘lmasa nashr qilish bloklanadi', () async {
      final video = createVideo(sourceUrl: null);

      await service.saveVideo(video);

      await service.updateStatus(video.id, VideoPublicationStatus.review);

      await service.updateStatus(video.id, VideoPublicationStatus.approved);

      final result = await service.updateStatus(
        video.id,
        VideoPublicationStatus.published,
      );

      expect(result, isFalse);

      final saved = await service.getVideoById(video.id);

      expect(saved!.status, VideoPublicationStatus.approved);
    });

    test('Noto‘g‘ri ketma-ketlikdagi holat almashinuvi rad etiladi', () async {
      final video = createVideo();

      await service.saveVideo(video);

      final result = await service.updateStatus(
        video.id,
        VideoPublicationStatus.approved,
      );

      expect(result, isFalse);
    });

    test('Arxivlangan video qoralamaga qaytariladi', () async {
      final video = createVideo();

      await service.saveVideo(video);

      await service.updateStatus(video.id, VideoPublicationStatus.archived);

      final restored = await service.updateStatus(
        video.id,
        VideoPublicationStatus.draft,
      );

      final saved = await service.getVideoById(video.id);

      expect(restored, isTrue);
      expect(saved!.status, VideoPublicationStatus.draft);
    });

    test('Nashr qilingan videolar alohida qaytariladi', () async {
      final video = createVideo();

      await service.saveVideo(video);

      await service.updateStatus(video.id, VideoPublicationStatus.review);

      await service.updateStatus(video.id, VideoPublicationStatus.approved);

      await service.updateStatus(video.id, VideoPublicationStatus.published);

      final published = await service.getPublishedVideos();

      expect(published.length, 1);
      expect(published.first.id, video.id);
    });

    test('Video o‘chirilgandan keyin topilmaydi', () async {
      final video = createVideo();

      await service.saveVideo(video);

      final deleted = await service.deleteVideo(video.id);
      final result = await service.getVideoById(video.id);

      expect(deleted, isTrue);
      expect(result, isNull);
    });

    test('Mavjud bo‘lmagan video holatini o‘zgartirib bo‘lmaydi', () async {
      final result = await service.updateStatus(
        'unknown-video',
        VideoPublicationStatus.review,
      );

      expect(result, isFalse);
    });
  });
}
