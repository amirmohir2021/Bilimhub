import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_localizations.dart';
import '../models/video_content.dart';
import '../services/video_content_service.dart';
import 'video_player_page.dart';

class VideoLibraryPage extends StatefulWidget {
  const VideoLibraryPage({super.key});

  @override
  State<VideoLibraryPage> createState() => _VideoLibraryPageState();
}

class _VideoLibraryPageState extends State<VideoLibraryPage> {
  static const Color primaryColor = Color(0xFF3468F5);

  static const String savedKey = 'bilimhub_saved_videos';
  static const String historyKey = 'bilimhub_video_history';

  final VideoContentService _videoService = VideoContentService();
  final TextEditingController _searchController = TextEditingController();

  List<VideoContent> _videos = [];
  List<String> _savedVideos = [];
  List<String> _watchedVideos = [];

  String _selectedAge = 'all';
  String _selectedCategory = 'all';
  String _selectedTab = 'all';
  String _selectedVideoLanguage = 'all';

  bool _isLoading = true;

  String get _language {
    final language = AppLocalizations.language;

    if (language == 'Русский') return 'ru';
    if (language == 'English') return 'en';

    return 'uz';
  }

  String tr(String key) {
    const translations = <String, Map<String, String>>{
      'uz': {
        'page_title': 'Video kutubxonasi',
        'header_title': 'BilimHub Video kutubxonasi',
        'header_subtitle':
            'Qiziqarli videolar orqali yangi bilimlarni kashf et!',
        'topics': 'Mavzu',
        'saved': 'Saqlangan',
        'watched': 'Ko‘rilgan',
        'age_title': 'Yosh guruhini tanlang',
        'categories': 'Yo‘nalishlar',
        'all': 'Barchasi',
        'saved_tab': 'Saqlanganlar',
        'watched_tab': 'Ko‘rilganlar',
        'search_hint': 'Video yoki mavzuni qidiring...',
        'video_topics': 'Video mavzulari',
        'not_found': 'Hozircha video topilmadi',
        'not_found_hint': 'Bu bo‘limda hali nashr qilingan videolar yo‘q yoki qidiruvga mos video topilmadi.',
        'minutes': 'daqiqa',
        'beginner': 'Boshlang‘ich',
        'intermediate': 'O‘rta',
        'advanced': 'Yuqori',
        'save': 'Saqlash',
        'saved_status': 'Saqlangan',
        'watched_status': 'Ko‘rilgan',
        'watch_video': 'Tomosha qilish',
        'video_coming_soon': 'Bu video uchun haqiqiy manba ulanmagan.',
        'clear_history': 'Tarixni tozalash',
        'confirm_clear_history':
            'Barcha ko‘rilgan videolar tarixini tozalamoqchimisiz?',
        'history_cleared': 'Ko‘rish tarixi tozalandi',
        'remove_from_history': 'Tarixdan o‘chirish',
        'cancel': 'Bekor qilish',
        'clear': 'Tozalash',
        'video_info': 'Video haqida',
        'source_ready': 'Video manbasi ulangan. Tomosha qilish mumkin.',
        'age_6_8': '6–8 yosh',
        'age_9_12': '9–12 yosh',
        'age_13_16': '13–16 yosh',
        'it': 'IT',
        'math': 'Matematika',
        'nature': 'Tabiat',
        'science': 'Fan',
        'language': 'Til',
        'art': 'San’at',
        'engineering': 'Muhandislik',
        'business': 'Biznes',
        'sport': 'Sport',
        'music': 'Musiqa',
        'society': 'Jamiyat',
        'life_skills': 'Hayotiy ko‘nikmalar',
        'count': 'ta',
        'video_language': 'Video tili',
        'all_languages': 'Barcha tillar',
        'uzbek_language': 'O‘zbekcha',
        'russian_language': 'Ruscha',
        'english_language': 'Inglizcha',
      },
      'ru': {
        'page_title': 'Видеотека',
        'header_title': 'Видеотека BilimHub',
        'header_subtitle': 'Открывай новые знания с помощью интересных видео!',
        'topics': 'Темы',
        'saved': 'Сохранено',
        'watched': 'Просмотрено',
        'age_title': 'Выберите возрастную группу',
        'categories': 'Направления',
        'all': 'Все',
        'saved_tab': 'Сохранённые',
        'watched_tab': 'Просмотренные',
        'search_hint': 'Поиск видео или темы...',
        'video_topics': 'Видеотемы',
        'not_found': 'Видео пока не найдено',
        'not_found_hint': 'В этом разделе пока нет опубликованных видео или совпадений по запросу.',
        'minutes': 'минут',
        'beginner': 'Начальный',
        'intermediate': 'Средний',
        'advanced': 'Продвинутый',
        'save': 'Сохранить',
        'saved_status': 'Сохранено',
        'watched_status': 'Просмотрено',
        'watch_video': 'Смотреть видео',
        'video_coming_soon': 'Источник этого видео ещё не подключён.',
        'clear_history': 'Очистить историю',
        'confirm_clear_history':
            'Вы действительно хотите очистить историю просмотренных видео?',
        'history_cleared': 'История просмотров очищена',
        'remove_from_history': 'Удалить из истории',
        'cancel': 'Отмена',
        'clear': 'Очистить',
        'video_info': 'О видео',
        'source_ready': 'Источник видео подключён. Можно смотреть.',
        'age_6_8': '6–8 лет',
        'age_9_12': '9–12 лет',
        'age_13_16': '13–16 лет',
        'it': 'IT',
        'math': 'Математика',
        'nature': 'Природа',
        'science': 'Наука',
        'language': 'Язык',
        'art': 'Искусство',
        'engineering': 'Инженерия',
        'business': 'Бизнес',
        'sport': 'Спорт',
        'music': 'Музыка',
        'society': 'Общество',
        'life_skills': 'Жизненные навыки',
        'count': 'шт.',
        'video_language': 'Язык видео',
        'all_languages': 'Все языки',
        'uzbek_language': 'Узбекский',
        'russian_language': 'Русский',
        'english_language': 'Английский',
      },
      'en': {
        'page_title': 'Video Library',
        'header_title': 'BilimHub Video Library',
        'header_subtitle': 'Discover new knowledge through engaging videos!',
        'topics': 'Topics',
        'saved': 'Saved',
        'watched': 'Watched',
        'age_title': 'Choose an age group',
        'categories': 'Categories',
        'all': 'All',
        'saved_tab': 'Saved',
        'watched_tab': 'Watched',
        'search_hint': 'Search videos or topics...',
        'video_topics': 'Video topics',
        'not_found': 'No videos found',
        'not_found_hint': 'There are no published videos yet, or no videos match your search.',
        'minutes': 'minutes',
        'beginner': 'Beginner',
        'intermediate': 'Intermediate',
        'advanced': 'Advanced',
        'save': 'Save',
        'saved_status': 'Saved',
        'watched_status': 'Watched',
        'watch_video': 'Watch video',
        'video_coming_soon':
            'A source for this video has not been connected yet.',
        'clear_history': 'Clear history',
        'confirm_clear_history':
            'Do you want to clear the entire watched videos history?',
        'history_cleared': 'Watch history cleared',
        'remove_from_history': 'Remove from history',
        'cancel': 'Cancel',
        'clear': 'Clear',
        'video_info': 'About this video',
        'source_ready': 'Video source is connected. Ready to watch.',
        'age_6_8': 'Ages 6–8',
        'age_9_12': 'Ages 9–12',
        'age_13_16': 'Ages 13–16',
        'it': 'IT',
        'math': 'Mathematics',
        'nature': 'Nature',
        'science': 'Science',
        'language': 'Languages',
        'art': 'Art',
        'engineering': 'Engineering',
        'business': 'Business',
        'sport': 'Sports',
        'music': 'Music',
        'society': 'Society',
        'life_skills': 'Life skills',
        'count': 'items',
        'video_language': 'Video language',
        'all_languages': 'All languages',
        'uzbek_language': 'Uzbek',
        'russian_language': 'Russian',
        'english_language': 'English',
      },
    };

    return translations[_language]?[key] ?? translations['uz']?[key] ?? key;
  }

  final List<String> _ages = ['all', '6_8', '9_12', '13_16'];

  final List<String> _categories = [
    'all',
    'it',
    'math',
    'nature',
    'science',
    'language',
    'art',
    'engineering',
    'business',
    'sport',
    'music',
    'society',
    'life_skills',
  ];

  String _ageLabel(String age) {
    switch (age) {
      case '6_8':
        return tr('age_6_8');
      case '9_12':
        return tr('age_9_12');
      case '13_16':
        return tr('age_13_16');
      default:
        return tr('all');
    }
  }

  String _categoryLabel(String category) {
    switch (category) {
      case 'it':
        return tr('it');
      case 'math':
        return tr('math');
      case 'nature':
        return tr('nature');
      case 'science':
        return tr('science');
      case 'language':
        return tr('language');
      case 'art':
        return tr('art');
      case 'engineering':
        return tr('engineering');
      case 'business':
        return tr('business');
      case 'sport':
        return tr('sport');
      case 'music':
        return tr('music');
      case 'society':
        return tr('society');
      case 'life_skills':
        return tr('life_skills');
      default:
        return tr('all');
    }
  }

  Color _videoColor(String category) {
    switch (category) {
      case 'it':
        return const Color(0xFF3468F5);
      case 'engineering':
        return const Color(0xFF0D9488);
      case 'math':
        return const Color(0xFF7C3AED);
      case 'science':
        return const Color(0xFF0891B2);
      case 'nature':
        return const Color(0xFF16A34A);
      case 'language':
        return const Color(0xFFEA580C);
      case 'art':
        return const Color(0xFFDB2777);
      case 'business':
        return const Color(0xFFCA8A04);
      case 'sport':
        return const Color(0xFFDC2626);
      case 'music':
        return const Color(0xFF9333EA);
      default:
        return const Color(0xFF64748B);
    }
  }

  IconData _videoIcon(String category) {
    switch (category) {
      case 'it':
        return Icons.code_rounded;
      case 'engineering':
        return Icons.precision_manufacturing_rounded;
      case 'math':
        return Icons.calculate_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'nature':
        return Icons.eco_rounded;
      case 'language':
        return Icons.language_rounded;
      case 'art':
        return Icons.palette_rounded;
      case 'business':
        return Icons.business_center_rounded;
      case 'sport':
        return Icons.sports_soccer_rounded;
      case 'music':
        return Icons.music_note_rounded;
      case 'society':
        return Icons.groups_rounded;
      case 'life_skills':
        return Icons.lightbulb_outline_rounded;
      default:
        return Icons.play_circle_outline_rounded;
    }
  }

  String _videoText(VideoContent video, String field) {
    if (field == 'title') {
      return video.title(_language);
    }
    return video.description(_language);
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        SharedPreferences.getInstance(),
        _videoService.getPublishedVideos(),
      ]);

      if (!mounted) return;

      final prefs = results[0] as SharedPreferences;
      final videos = results[1] as List<VideoContent>;

      setState(() {
        _videos = videos;
        _savedVideos = prefs.getStringList(savedKey) ?? [];
        _watchedVideos = prefs.getStringList(historyKey) ?? [];
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      _showMessage(tr('not_found_hint'));
    }
  }

  Future<void> _toggleSaved(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final updated = List<String>.from(_savedVideos);

      if (updated.contains(id)) {
        updated.remove(id);
      } else {
        updated.add(id);
      }

      final saved = await prefs.setStringList(savedKey, updated);

      if (!saved || !mounted) return;

      setState(() => _savedVideos = updated);
    } catch (_) {
      if (mounted) _showMessage(tr('not_found_hint'));
    }
  }

  Future<void> _removeWatched(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final updated = List<String>.from(_watchedVideos)..remove(id);

      final saved = await prefs.setStringList(historyKey, updated);

      if (!saved || !mounted) return;

      setState(() => _watchedVideos = updated);
    } catch (_) {
      if (mounted) _showMessage(tr('not_found_hint'));
    }
  }

  Future<void> _clearWatchedHistory() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr('clear_history')),
        content: Text(tr('confirm_clear_history')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr('clear')),
          ),
        ],
      ),
    );

    if (shouldClear != true || !mounted) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setStringList(historyKey, []);

      if (!saved || !mounted) return;

      setState(() => _watchedVideos = []);
      _showMessage(tr('history_cleared'));
    } catch (_) {
      if (mounted) _showMessage(tr('not_found_hint'));
    }
  }

  Future<void> _openVideoPlayer(VideoContent video) async {
    final videoUrl = video.sourceUrl?.trim() ?? '';

    if (!video.canBePlayed || videoUrl.isEmpty) {
      _showMessage(tr('video_coming_soon'));
      return;
    }

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => VideoPlayerPage(
          title: video.title(_language),
          videoUrl: videoUrl,
          videoId: video.id,
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadData();
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<VideoContent> get _filteredVideos {
    final query = _searchController.text.trim().toLowerCase();

    return _videos.where((video) {
      final title = _videoText(video, 'title').toLowerCase();
      final description = _videoText(video, 'description').toLowerCase();
      final category = _categoryLabel(video.category).toLowerCase();

      final matchesSearch =
          title.contains(query) ||
          description.contains(query) ||
          category.contains(query);

      final matchesAge = _selectedAge == 'all' || video.age == _selectedAge;

      final matchesCategory =
          _selectedCategory == 'all' || video.category == _selectedCategory;

      final matchesLanguage =
          _selectedVideoLanguage == 'all' ||
          video.language.name == _selectedVideoLanguage;

      bool matchesTab = true;

      if (_selectedTab == 'saved') {
        matchesTab = _savedVideos.contains(video.id);
      } else if (_selectedTab == 'watched') {
        matchesTab = _watchedVideos.contains(video.id);
      }

      return matchesSearch &&
          matchesAge &&
          matchesCategory &&
          matchesLanguage &&
          matchesTab;
    }).toList();
  }

  Future<void> _showVideoDetails(VideoContent video) async {
    final id = video.id;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final colors = Theme.of(sheetContext).colorScheme;
        final videoColor = _videoColor(video.category);

        return StatefulBuilder(
          builder: (context, updateSheet) {
            final isSaved = _savedVideos.contains(id);
            final isWatched = _watchedVideos.contains(id);

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.outlineVariant,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      width: double.infinity,
                      height: 150,
                      decoration: BoxDecoration(
                        color: videoColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (video.thumbnailUrl != null &&
                              video.thumbnailUrl!.trim().isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.network(
                                video.thumbnailUrl!,
                                width: double.infinity,
                                height: 150,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Icon(
                                  _videoIcon(video.category),
                                  size: 64,
                                  color: videoColor,
                                ),
                              ),
                            )
                          else
                            Icon(
                              _videoIcon(video.category),
                              size: 64,
                              color: videoColor,
                            ),
                          Positioned(
                            bottom: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: videoColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                size: 22,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _videoText(video, 'title'),
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _videoText(video, 'description'),
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _detailChip(
                          Icons.category_outlined,
                          _categoryLabel(video.category),
                        ),
                        _detailChip(Icons.people_outline, _ageLabel(video.age)),
                        _detailChip(
                          Icons.schedule_outlined,
                          '${video.duration} ${tr('minutes')}',
                        ),
                        _detailChip(Icons.signal_cellular_alt, tr(video.level)),
                        _detailChip(
                          Icons.language,
                          tr(
                            video.language == VideoLanguage.uz
                                ? 'uzbek_language'
                                : video.language == VideoLanguage.ru
                                ? 'russian_language'
                                : 'english_language',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: 0.55,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tr('source_ready'),
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await _toggleSaved(id);
                              updateSheet(() {});
                            },
                            icon: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                            ),
                            label: Text(
                              isSaved ? tr('saved_status') : tr('save'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _openVideoPlayer(video);
                            },
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(tr('watch_video')),
                          ),
                        ),
                      ],
                    ),
                    if (isWatched) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 18,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            tr('watched_status'),
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3468F5), Color(0xFF5B8CFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.play_circle_fill_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  tr('header_title'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            tr('header_subtitle'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 22,
            runSpacing: 12,
            children: [
              _headerStat(
                Icons.video_library_outlined,
                '${_videos.length}',
                tr('topics'),
              ),
              _headerStat(
                Icons.bookmark_outline,
                '${_savedVideos.length}',
                tr('saved'),
              ),
              _headerStat(
                Icons.check_circle_outline,
                '${_watchedVideos.length}',
                tr('watched'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerStat(IconData icon, String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 19, color: Colors.white),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAgeFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('age_title'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _ages.map((age) {
              final selected = _selectedAge == age;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_ageLabel(age)),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedAge = age);
                  },
                  selectedColor: primaryColor.withValues(alpha: 0.15),
                  side: BorderSide(
                    color: selected
                        ? primaryColor
                        : Theme.of(context).colorScheme.outlineVariant,
                  ),
                  labelStyle: TextStyle(
                    color: selected
                        ? primaryColor
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageFilters() {
    final languages = <String, String>{
      'all': tr('all_languages'),
      'uz': tr('uzbek_language'),
      'ru': tr('russian_language'),
      'en': tr('english_language'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('video_language'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: languages.entries.map((entry) {
              final selected = _selectedVideoLanguage == entry.key;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(entry.value),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _selectedVideoLanguage = entry.key;
                    });
                  },
                  selectedColor: primaryColor.withValues(alpha: 0.15),
                  side: BorderSide(
                    color: selected
                        ? primaryColor
                        : Theme.of(context).colorScheme.outlineVariant,
                  ),
                  labelStyle: TextStyle(
                    color: selected
                        ? primaryColor
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('categories'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories.map((category) {
              final selected = _selectedCategory == category;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(_categoryLabel(category)),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                  selectedColor: primaryColor.withValues(alpha: 0.15),
                  checkmarkColor: primaryColor,
                  labelStyle: TextStyle(
                    color: selected
                        ? primaryColor
                        : Theme.of(context).colorScheme.onSurface,
                    fontSize: 12,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    final tabs = [
      ('all', tr('all')),
      ('saved', tr('saved_tab')),
      ('watched', tr('watched_tab')),
    ];

    return Row(
      children: tabs.map((tab) {
        final selected = _selectedTab == tab.$1;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() => _selectedTab = tab.$1);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: selected
                      ? primaryColor
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    tab.$2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildVideoCard(VideoContent video) {
    final colors = Theme.of(context).colorScheme;
    final id = video.id;
    final isSaved = _savedVideos.contains(id);
    final isWatched = _watchedVideos.contains(id);
    final videoColor = _videoColor(video.category);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showVideoDetails(video),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: videoColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (video.thumbnailUrl != null &&
                        video.thumbnailUrl!.trim().isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.network(
                          video.thumbnailUrl!,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            _videoIcon(video.category),
                            size: 42,
                            color: videoColor,
                          ),
                        ),
                      )
                    else
                      Icon(
                        _videoIcon(video.category),
                        size: 42,
                        color: videoColor,
                      ),
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: videoColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 17,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _categoryLabel(video.category),
                            style: TextStyle(
                              color: videoColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        if (isWatched)
                          const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 17,
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _videoText(video, 'title'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      _ageLabel(video.age),
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 13,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${video.duration} ${tr('minutes')}',
                          style: TextStyle(
                            fontSize: 10,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        if (_selectedTab == 'watched')
                          IconButton(
                            tooltip: tr('remove_from_history'),
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 34,
                              minHeight: 34,
                            ),
                            padding: EdgeInsets.zero,
                            onPressed: () => _removeWatched(id),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: colors.onSurfaceVariant,
                              size: 19,
                            ),
                          ),
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _toggleSaved(id),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                              color: isSaved
                                  ? primaryColor
                                  : colors.onSurfaceVariant,
                              size: 21,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 45),
      child: Column(
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 55,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            tr('not_found'),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            tr('not_found_hint'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final videos = _filteredVideos;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('page_title'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          if (_watchedVideos.isNotEmpty)
            IconButton(
              tooltip: tr('clear_history'),
              onPressed: _clearWatchedHistory,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  _buildHeader(),
                  const SizedBox(height: 22),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: tr('search_hint'),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                      filled: true,
                      fillColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildAgeFilters(),
                  const SizedBox(height: 18),
                  _buildLanguageFilters(),
                  const SizedBox(height: 18),
                  _buildCategories(),
                  const SizedBox(height: 20),
                  _buildTabs(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tr('video_topics'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${videos.length} ${tr('count')}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (videos.isEmpty)
                    _buildEmptyState()
                  else
                    ...videos.map(
                      (video) => Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: _buildVideoCard(video),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
