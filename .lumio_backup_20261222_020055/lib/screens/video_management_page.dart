import 'package:flutter/material.dart';

import '../core/localization/app_localizations.dart';
import '../models/video_content.dart';
import '../services/video_content_service.dart';
import 'youtube_video_search_page.dart';

class VideoManagementPage extends StatefulWidget {
  const VideoManagementPage({super.key});

  @override
  State<VideoManagementPage> createState() => _VideoManagementPageState();
}

class _VideoManagementPageState extends State<VideoManagementPage> {
  static const Color primaryColor = Color(0xFF3468F5);

  final VideoContentService _service = VideoContentService();

  List<VideoContent> _videos = [];
  bool _isLoading = true;
  String _filter = 'all';

  String get _language {
    final language = AppLocalizations.language;
    if (language == 'Русский') return 'ru';
    if (language == 'English') return 'en';
    return 'uz';
  }

  String _text(String uz, String ru, String en) {
    switch (_language) {
      case 'ru':
        return ru;
      case 'en':
        return en;
      default:
        return uz;
    }
  }

  String _videoLanguageLabel(VideoLanguage language) {
    switch (language) {
      case VideoLanguage.uz:
        return 'O‘zbekcha';
      case VideoLanguage.ru:
        return 'Русский';
      case VideoLanguage.en:
        return 'English';
    }
  }

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    final videos = await _service.getAllVideos();

    if (!mounted) return;

    setState(() {
      _videos = videos;
      _isLoading = false;
    });
  }

  List<VideoContent> get _filteredVideos {
    if (_filter == 'all') return _videos;

    return _videos.where((video) => video.status.name == _filter).toList();
  }

  String _statusLabel(VideoPublicationStatus status) {
    switch (status) {
      case VideoPublicationStatus.draft:
        return _text('Qoralama', 'Черновик', 'Draft');
      case VideoPublicationStatus.review:
        return _text('Tekshiruvda', 'На проверке', 'In review');
      case VideoPublicationStatus.approved:
        return _text('Tasdiqlangan', 'Одобрено', 'Approved');
      case VideoPublicationStatus.published:
        return _text('Nashr qilingan', 'Опубликовано', 'Published');
      case VideoPublicationStatus.archived:
        return _text('Arxivlangan', 'В архиве', 'Archived');
    }
  }

  Future<void> _openEditor({VideoContent? video, bool isImport = false}) async {
    final result = await Navigator.push<VideoContent>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            VideoContentEditorPage(video: video, isImport: isImport),
      ),
    );

    if (result == null || !mounted) return;

    final saved = await _service.saveVideo(result);

    if (!mounted) return;

    if (saved) {
      await _loadVideos();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _text('Video saqlandi', 'Видео сохранено', 'Video saved'),
          ),
        ),
      );
    }
  }

  Future<void> _searchYouTube() async {
    final selection = await Navigator.push<YouTubeVideoSearchSelection>(
      context,
      MaterialPageRoute(builder: (_) => const YouTubeVideoSearchPage()),
    );

    if (!mounted || selection == null) return;

    final selected = selection.video;
    final searchLanguage = selection.searchLanguage;

    final videoLanguage = switch (searchLanguage) {
      'ru' => VideoLanguage.ru,
      'en' => VideoLanguage.en,
      _ => VideoLanguage.uz,
    };

    final now = DateTime.now();

    final candidate = VideoContent(
      id: 'youtube_${selected.videoId}',

      // YouTube natijasi qidiruv tiliga mos maydonga joylashtiriladi.
      // Boshqa tillardagi maydonlar muharrirda to‘ldiriladi.
      titleUz: searchLanguage == 'uz' ? selected.title : '',
      titleRu: searchLanguage == 'ru' ? selected.title : '',
      titleEn: searchLanguage == 'en' ? selected.title : '',

      descriptionUz: searchLanguage == 'uz' ? selected.description : '',
      descriptionRu: searchLanguage == 'ru' ? selected.description : '',
      descriptionEn: searchLanguage == 'en' ? selected.description : '',

      category: 'it',
      age: '9_12',
      duration: 0,
      level: 'beginner',
      language: videoLanguage,
      sourceType: VideoSourceType.youtube,
      sourceUrl: selected.videoUrl,
      thumbnailUrl: selected.thumbnailUrl,
      status: VideoPublicationStatus.draft,
      createdAt: now,
    );

    await _openEditor(video: candidate, isImport: true);
  }

  Future<void> _changeStatus(
    VideoContent video,
    VideoPublicationStatus status,
  ) async {
    if (status == VideoPublicationStatus.published &&
        (!video.isReadyForReview || !video.hasVideoSource)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _text(
              'Nashr qilish uchun ma’lumotlar va video manbasi to‘liq bo‘lishi kerak.',
              'Для публикации заполните данные и укажите источник видео.',
              'Complete the information and add a video source before publishing.',
            ),
          ),
        ),
      );
      return;
    }

    if (status == VideoPublicationStatus.published &&
        video.status != VideoPublicationStatus.approved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _text(
              'Avval video tasdiqlanishi kerak.',
              'Сначала видео должно быть одобрено.',
              'The video must be approved first.',
            ),
          ),
        ),
      );
      return;
    }

    final success = await _service.updateStatus(video.id, status);

    if (!mounted) return;

    if (success) {
      await _loadVideos();
    }
  }

  Future<void> _deleteVideo(VideoContent video) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          _text('Videoni o‘chirish', 'Удалить видео', 'Delete video'),
        ),
        content: Text(
          _text(
            'Ushbu videoni o‘chirmoqchimisiz?',
            'Вы действительно хотите удалить это видео?',
            'Are you sure you want to delete this video?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_text('Bekor qilish', 'Отмена', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_text('O‘chirish', 'Удалить', 'Delete')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await _service.deleteVideo(video.id);

    if (!mounted) return;

    if (success) {
      await _loadVideos();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(
          _text('Video boshqaruvi', 'Управление видео', 'Video management'),
        ),
        actions: [
          IconButton(
            tooltip: _text(
              'YouTube’dan qidirish',
              'Поиск на YouTube',
              'Search YouTube',
            ),
            onPressed: _searchYouTube,
            icon: const Icon(Icons.smart_display_outlined),
          ),
          IconButton(
            tooltip: _text('Yangilash', 'Обновить', 'Refresh'),
            onPressed: _loadVideos,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(_text('Video qo‘shish', 'Добавить видео', 'Add video')),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildSummary(colors),
                _buildFilters(colors),
                Expanded(
                  child: _filteredVideos.isEmpty
                      ? _buildEmptyState(colors)
                      : RefreshIndicator(
                          onRefresh: _loadVideos,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                            itemCount: _filteredVideos.length,
                            itemBuilder: (context, index) {
                              final video = _filteredVideos[index];
                              return _buildVideoCard(video, colors);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildSummary(ColorScheme colors) {
    final draft = _videos
        .where((v) => v.status == VideoPublicationStatus.draft)
        .length;
    final review = _videos
        .where((v) => v.status == VideoPublicationStatus.review)
        .length;
    final published = _videos
        .where((v) => v.status == VideoPublicationStatus.published)
        .length;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _summaryCard(
            _text('Jami', 'Всего', 'Total'),
            _videos.length.toString(),
            Icons.video_library_outlined,
            colors,
          ),
          const SizedBox(width: 8),
          _summaryCard(
            _text('Qoralama', 'Черновики', 'Drafts'),
            draft.toString(),
            Icons.edit_note_rounded,
            colors,
          ),
          const SizedBox(width: 8),
          _summaryCard(
            _text('Tekshiruv', 'Проверка', 'Review'),
            review.toString(),
            Icons.fact_check_outlined,
            colors,
          ),
          const SizedBox(width: 8),
          _summaryCard(
            _text('Nashr', 'Публикации', 'Published'),
            published.toString(),
            Icons.public_rounded,
            colors,
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
    String title,
    String value,
    IconData icon,
    ColorScheme colors,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: primaryColor, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters(ColorScheme colors) {
    final filters = <String, String>{
      'all': _text('Barchasi', 'Все', 'All'),
      'draft': _text('Qoralama', 'Черновик', 'Draft'),
      'review': _text('Tekshiruv', 'Проверка', 'Review'),
      'approved': _text('Tasdiqlangan', 'Одобрено', 'Approved'),
      'published': _text('Nashr qilingan', 'Опубликовано', 'Published'),
      'archived': _text('Arxiv', 'Архив', 'Archived'),
    };

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: filters.entries.map((entry) {
          final selected = _filter == entry.key;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(entry.value),
              selected: selected,
              onSelected: (_) => setState(() => _filter = entry.key),
              selectedColor: primaryColor.withValues(alpha: 0.15),
              side: BorderSide(
                color: selected ? primaryColor : colors.outlineVariant,
              ),
              labelStyle: TextStyle(
                color: selected ? primaryColor : colors.onSurface,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme colors) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.video_library_outlined,
              size: 64,
              color: colors.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              _text(
                'Hozircha video mavjud emas',
                'Пока видео нет',
                'No videos yet',
              ),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              _text(
                'Birinchi videoni qo‘shish uchun + tugmasini bosing.',
                'Нажмите +, чтобы добавить первое видео.',
                'Tap + to add your first video.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoCard(VideoContent video, ColorScheme colors) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    video.sourceType == VideoSourceType.youtube
                        ? Icons.smart_display_rounded
                        : Icons.video_file_outlined,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title(_language),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${video.category} • ${video.duration} ${_text('daqiqa', 'мин.', 'min')} • ${_videoLanguageLabel(video.language)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') _openEditor(video: video);
                    if (value == 'delete') _deleteVideo(video);
                    if (value == 'review') {
                      _changeStatus(video, VideoPublicationStatus.review);
                    }
                    if (value == 'approve') {
                      _changeStatus(video, VideoPublicationStatus.approved);
                    }
                    if (value == 'publish') {
                      _changeStatus(video, VideoPublicationStatus.published);
                    }
                    if (value == 'archive') {
                      _changeStatus(video, VideoPublicationStatus.archived);
                    }
                    if (value == 'draft') {
                      _changeStatus(video, VideoPublicationStatus.draft);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(_text('Tahrirlash', 'Изменить', 'Edit')),
                    ),
                    if (video.status == VideoPublicationStatus.draft)
                      PopupMenuItem(
                        value: 'review',
                        child: Text(
                          _text(
                            'Tekshiruvga yuborish',
                            'Отправить на проверку',
                            'Send for review',
                          ),
                        ),
                      ),
                    if (video.status == VideoPublicationStatus.review)
                      PopupMenuItem(
                        value: 'approve',
                        child: Text(_text('Tasdiqlash', 'Одобрить', 'Approve')),
                      ),
                    if (video.status == VideoPublicationStatus.approved)
                      PopupMenuItem(
                        value: 'publish',
                        child: Text(
                          _text('Nashr qilish', 'Опубликовать', 'Publish'),
                        ),
                      ),
                    if (video.status != VideoPublicationStatus.archived)
                      PopupMenuItem(
                        value: 'archive',
                        child: Text(_text('Arxivlash', 'В архив', 'Archive')),
                      ),
                    if (video.status != VideoPublicationStatus.draft)
                      PopupMenuItem(
                        value: 'draft',
                        child: Text(
                          _text(
                            'Qoralamaga qaytarish',
                            'Вернуть в черновик',
                            'Move to draft',
                          ),
                        ),
                      ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        _text('O‘chirish', 'Удалить', 'Delete'),
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _statusChip(video.status),
                const Spacer(),
                Text(
                  video.hasVideoSource
                      ? _text('Manba mavjud', 'Источник есть', 'Source added')
                      : _text(
                          'Manba kiritilmagan',
                          'Источник не указан',
                          'No source',
                        ),
                  style: TextStyle(
                    fontSize: 11,
                    color: video.hasVideoSource
                        ? Colors.green
                        : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(VideoPublicationStatus status) {
    final color = switch (status) {
      VideoPublicationStatus.draft => Colors.blueGrey,
      VideoPublicationStatus.review => Colors.orange,
      VideoPublicationStatus.approved => Colors.green,
      VideoPublicationStatus.published => Colors.blue,
      VideoPublicationStatus.archived => Colors.grey,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class VideoContentEditorPage extends StatefulWidget {
  final VideoContent? video;
  final bool isImport;

  const VideoContentEditorPage({super.key, this.video, this.isImport = false});

  @override
  State<VideoContentEditorPage> createState() => _VideoContentEditorPageState();
}

class _VideoContentEditorPageState extends State<VideoContentEditorPage> {
  static const Color primaryColor = Color(0xFF3468F5);

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleUz;
  late final TextEditingController _titleRu;
  late final TextEditingController _titleEn;
  late final TextEditingController _descriptionUz;
  late final TextEditingController _descriptionRu;
  late final TextEditingController _descriptionEn;
  late final TextEditingController _duration;
  late final TextEditingController _sourceUrl;
  late final TextEditingController _thumbnailUrl;

  String _category = 'it';
  String _age = '9_12';
  String _level = 'beginner';

  VideoSourceType _sourceType = VideoSourceType.bilimHub;
  VideoLanguage _videoLanguage = VideoLanguage.uz;

  bool _isSaving = false;

  String get _language {
    final language = AppLocalizations.language;
    if (language == 'Русский') return 'ru';
    if (language == 'English') return 'en';
    return 'uz';
  }

  String _text(String uz, String ru, String en) {
    switch (_language) {
      case 'ru':
        return ru;
      case 'en':
        return en;
      default:
        return uz;
    }
  }

  @override
  void initState() {
    super.initState();

    final video = widget.video;

    _titleUz = TextEditingController(text: video?.titleUz ?? '');
    _titleRu = TextEditingController(text: video?.titleRu ?? '');
    _titleEn = TextEditingController(text: video?.titleEn ?? '');
    _descriptionUz = TextEditingController(text: video?.descriptionUz ?? '');
    _descriptionRu = TextEditingController(text: video?.descriptionRu ?? '');
    _descriptionEn = TextEditingController(text: video?.descriptionEn ?? '');

    _duration = TextEditingController(
      text: video == null || video.duration == 0
          ? ''
          : video.duration.toString(),
    );

    _sourceUrl = TextEditingController(text: video?.sourceUrl ?? '');
    _thumbnailUrl = TextEditingController(text: video?.thumbnailUrl ?? '');

    _category = video?.category ?? 'it';
    _age = video?.age ?? '9_12';
    _level = video?.level ?? 'beginner';
    _sourceType = video?.sourceType ?? VideoSourceType.bilimHub;
    _videoLanguage = video?.language ?? VideoLanguage.uz;
  }

  @override
  void dispose() {
    _titleUz.dispose();
    _titleRu.dispose();
    _titleEn.dispose();
    _descriptionUz.dispose();
    _descriptionRu.dispose();
    _descriptionEn.dispose();
    _duration.dispose();
    _sourceUrl.dispose();
    _thumbnailUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final existing = widget.video;
    final duration = int.tryParse(_duration.text.trim());

    if (duration == null || duration <= 0) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _text(
              'Video davomiyligi 1 daqiqadan kam bo‘lmasligi kerak.',
              'Продолжительность видео должна быть не менее 1 минуты.',
              'Video duration must be at least 1 minute.',
            ),
          ),
        ),
      );
      return;
    }

    final video = VideoContent(
      id: existing?.id ?? 'video_${DateTime.now().microsecondsSinceEpoch}',
      titleUz: _titleUz.text.trim(),
      titleRu: _titleRu.text.trim(),
      titleEn: _titleEn.text.trim(),
      descriptionUz: _descriptionUz.text.trim(),
      descriptionRu: _descriptionRu.text.trim(),
      descriptionEn: _descriptionEn.text.trim(),
      category: _category,
      age: _age,
      duration: duration,
      level: _level,
      sourceType: _sourceType,
      language: _videoLanguage,
      sourceUrl: _sourceUrl.text.trim().isEmpty ? null : _sourceUrl.text.trim(),
      thumbnailUrl: _thumbnailUrl.text.trim().isEmpty
          ? null
          : _thumbnailUrl.text.trim(),
      status: existing?.status ?? VideoPublicationStatus.draft,
      createdAt: existing?.createdAt ?? DateTime.now(),
      publishedAt: existing?.publishedAt,
    );

    if (!mounted) return;

    Navigator.pop(context, video);
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
    String? hint,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          alignLabelWithHint: maxLines > 1,
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return _text(
              'Bu maydon majburiy',
              'Это поле обязательно',
              'This field is required',
            );
          }

          if (keyboardType == TextInputType.number &&
              value != null &&
              value.trim().isNotEmpty) {
            final number = int.tryParse(value.trim());

            if (number == null || number <= 0) {
              return _text(
                'Musbat butun son kiriting',
                'Введите положительное целое число',
                'Enter a positive whole number',
              );
            }
          }

          return null;
        },
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.video != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isImport
              ? _text(
                  'YouTube videosini import qilish',
                  'Импорт видео с YouTube',
                  'Import YouTube video',
                )
              : isEditing
              ? _text('Videoni tahrirlash', 'Изменить видео', 'Edit video')
              : _text('Yangi video', 'Новое видео', 'New video'),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.isImport) ...[
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4DF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFD58A)),
                ),
                child: Text(
                  _text(
                    'YouTube’dan olingan ma’lumotlarni tekshiring. '
                        'Sarlavha va tavsif qidiruv tiliga mos maydonga joylashtirildi. '
                        'Qidiruv tili videoning haqiqiy tilini kafolatlamaydi, '
                        'shuning uchun video tilini ham tekshiring. '
                        'O‘zbekcha sarlavha va tavsifni to‘ldiring, '
                        'davomiyligini daqiqalarda kiriting. '
                        'Video qoralama sifatida saqlanadi.',
                    'Проверьте данные из YouTube. '
                        'Название и описание помещены в поля выбранного языка поиска. '
                        'Язык поиска не гарантирует фактический язык видео. '
                        'Проверьте язык видео, заполните узбекские название и описание '
                        'и укажите длительность в минутах. '
                        'Видео сохранится как черновик.',
                    'Review the YouTube metadata. The title and description '
                        'were placed in the fields matching the search language. '
                        'The search language does not guarantee the actual video language. '
                        'Check the video language, complete the Uzbek title and description, '
                        'and enter the duration in minutes. The video will be saved as a draft.',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF805500),
                    height: 1.5,
                  ),
                ),
              ),
            ],
            _sectionTitle(
              _text(
                'Asosiy ma’lumotlar',
                'Основная информация',
                'Basic information',
              ),
            ),
            _field(
              _text(
                'Sarlavha (o‘zbekcha)',
                'Название (узбекский)',
                'Title (Uzbek)',
              ),
              _titleUz,
              required: true,
            ),
            _field(
              _text(
                'Sarlavha (ruscha)',
                'Название (русский)',
                'Title (Russian)',
              ),
              _titleRu,
            ),
            _field(
              _text(
                'Sarlavha (inglizcha)',
                'Название (английский)',
                'Title (English)',
              ),
              _titleEn,
            ),
            _field(
              _text(
                'Tavsif (o‘zbekcha)',
                'Описание (узбекский)',
                'Description (Uzbek)',
              ),
              _descriptionUz,
              maxLines: 3,
              required: true,
            ),
            _field(
              _text(
                'Tavsif (ruscha)',
                'Описание (русский)',
                'Description (Russian)',
              ),
              _descriptionRu,
              maxLines: 3,
            ),
            _field(
              _text(
                'Tavsif (inglizcha)',
                'Описание (английский)',
                'Description (English)',
              ),
              _descriptionEn,
              maxLines: 3,
            ),
            _sectionTitle(
              _text('Tasniflash', 'Категоризация', 'Classification'),
            ),
            _dropdown<String>(
              label: _text(
                'Fan / yo‘nalish',
                'Предмет / направление',
                'Subject / category',
              ),
              value: _category,
              items: const [
                DropdownMenuItem(value: 'it', child: Text('IT')),
                DropdownMenuItem(value: 'math', child: Text('Matematika')),
                DropdownMenuItem(value: 'science', child: Text('Fan')),
                DropdownMenuItem(value: 'nature', child: Text('Tabiat')),
                DropdownMenuItem(value: 'language', child: Text('Til')),
                DropdownMenuItem(value: 'art', child: Text('San’at')),
                DropdownMenuItem(
                  value: 'engineering',
                  child: Text('Muhandislik'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            _dropdown<VideoLanguage>(
              label: _text('Video tili', 'Язык видео', 'Video language'),
              value: _videoLanguage,
              items: const [
                DropdownMenuItem(
                  value: VideoLanguage.uz,
                  child: Text('O‘zbekcha'),
                ),
                DropdownMenuItem(
                  value: VideoLanguage.ru,
                  child: Text('Русский'),
                ),
                DropdownMenuItem(
                  value: VideoLanguage.en,
                  child: Text('English'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _videoLanguage = value);
                }
              },
            ),
            _dropdown<String>(
              label: _text('Yosh guruhi', 'Возрастная группа', 'Age group'),
              value: _age,
              items: [
                DropdownMenuItem(
                  value: '6_8',
                  child: Text(_text('6–8 yosh', '6–8 лет', 'Ages 6–8')),
                ),
                DropdownMenuItem(
                  value: '9_12',
                  child: Text(_text('9–12 yosh', '9–12 лет', 'Ages 9–12')),
                ),
                DropdownMenuItem(
                  value: '13_16',
                  child: Text(_text('13–16 yosh', '13–16 лет', 'Ages 13–16')),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _age = value);
              },
            ),
            _dropdown<String>(
              label: _text(
                'Qiyinlik darajasi',
                'Уровень сложности',
                'Difficulty',
              ),
              value: _level,
              items: [
                DropdownMenuItem(
                  value: 'beginner',
                  child: Text(_text('Boshlang‘ich', 'Начальный', 'Beginner')),
                ),
                DropdownMenuItem(
                  value: 'intermediate',
                  child: Text(_text('O‘rta', 'Средний', 'Intermediate')),
                ),
                DropdownMenuItem(
                  value: 'advanced',
                  child: Text(_text('Yuqori', 'Продвинутый', 'Advanced')),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _level = value);
              },
            ),
            _field(
              _text(
                'Davomiyligi (daqiqa)',
                'Длительность (минуты)',
                'Duration (minutes)',
              ),
              _duration,
              keyboardType: TextInputType.number,
              required: true,
            ),
            _sectionTitle(
              _text('Video manbasi', 'Источник видео', 'Video source'),
            ),
            _dropdown<VideoSourceType>(
              label: _text('Manba turi', 'Тип источника', 'Source type'),
              value: _sourceType,
              items: const [
                DropdownMenuItem(
                  value: VideoSourceType.bilimHub,
                  child: Text('BilimHub MP4'),
                ),
                DropdownMenuItem(
                  value: VideoSourceType.youtube,
                  child: Text('YouTube'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _sourceType = value);
              },
            ),
            _field(
              _text(
                'Video havolasi (hozircha ixtiyoriy)',
                'Ссылка на видео (необязательно)',
                'Video URL (optional)',
              ),
              _sourceUrl,
              hint: _sourceType == VideoSourceType.youtube
                  ? 'https://www.youtube.com/watch?v=...'
                  : 'https://server.example/video.mp4',
            ),
            _field(
              _text(
                'Muqova rasmi havolasi (ixtiyoriy)',
                'Ссылка на обложку (необязательно)',
                'Thumbnail URL (optional)',
              ),
              _thumbnailUrl,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _text(
                  'Haqiqiy video manbasi keyinroq ham qo‘shilishi mumkin. '
                      'Manbasiz video nashr qilinmaydi.',
                  'Источник видео можно добавить позже. '
                      'Видео без источника не будет опубликовано.',
                  'A real video source can be added later. '
                      'Videos without a source cannot be published.',
                ),
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: primaryColor,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(_text('Saqlash', 'Сохранить', 'Save')),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 14),
      child: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      ),
    );
  }
}
