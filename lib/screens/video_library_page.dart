import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_localizations.dart';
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

  final TextEditingController _searchController = TextEditingController();

  List<String> _savedVideos = [];
  List<String> _watchedVideos = [];

  String _selectedAge = 'all';
  String _selectedCategory = 'all';
  String _selectedTab = 'all';

  bool _isLoading = true;

  String get _language {
    final language = AppLocalizations.language;

    if (language == 'Русский') return 'ru';
    if (language == 'English') return 'en';

    return 'uz';
  }

  String tr(String key) {
    final translations = <String, Map<String, String>>{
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
        'not_found_hint': 'Boshqa yo‘nalish yoki qidiruv so‘zini tanlang.',
        'minutes': 'daqiqa',
        'beginner': 'Boshlang‘ich',
        'intermediate': 'O‘rta',
        'save': 'Saqlash',
        'saved_status': 'Saqlangan',
        'watched_status': 'Ko‘rilgan',
        'watch_video': 'Tomosha qilish',
        'video_coming_soon': 'Bu video uchun haqiqiy manba hali ulanmagan. Video tez orada qo‘shiladi.',
        'clear_history': 'Tarixni tozalash',
        'confirm_clear_history':
            'Barcha ko‘rilgan videolar tarixini tozalamoqchimisiz?',
        'history_cleared': 'Ko‘rish tarixi tozalandi',
        'remove_from_history': 'Tarixdan o‘chirish',
        'cancel': 'Bekor qilish',
        'clear': 'Tozalash',
        'video_info': 'Video haqida',
        'sample_notice': 'Bu hozircha video katalogidagi namuna. Haqiqiy videolar manbasi ulangandan keyin tomosha qilish mumkin bo‘ladi.',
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
        'count': 'ta',
        'python_title': 'Python dasturlashga kirish',
        'python_desc': 'Dasturlash nima ekanini va Python yordamida ilk dasturingizni qanday yaratishni o‘rganing.',
        'robot_title': 'Robototexnika olamiga sayohat',
        'robot_desc': 'Robotlar qanday ishlashi va ularning kundalik hayotdagi vazifalari bilan tanishing.',
        'math_title': 'Matematikaning qiziqarli sirlari',
        'math_desc': 'Sonlar, mantiqiy savollar va kundalik hayotdagi matematik qoidalarni o‘rganing.',
        'space_title': 'Koinot va sayyoralar',
        'space_desc': 'Quyosh tizimi, sayyoralar va yulduzlar haqida qiziqarli ma’lumotlar.',
        'nature_title': 'Tabiatni asraylik',
        'nature_desc': 'Atrof-muhitni muhofaza qilish va tabiatga g‘amxo‘rlik qilishni o‘rganing.',
        'english_title': 'Ingliz tilidagi ilk so‘zlar',
        'english_desc': 'Kundalik hayotda ishlatiladigan inglizcha so‘z va iboralarni o‘rganing.',
        'design_title': 'Dizayn va ijodkorlik',
        'design_desc': 'Ranglar, shakllar va oddiy dizayn qoidalari orqali ijodiy fikrlashni rivojlantiring.',
        'science_title': 'Oddiy ilmiy tajribalar',
        'science_desc': 'Tabiat hodisalarini tushunishga yordam beradigan xavfsiz tajribalar bilan tanishing.',
        'flutter_title': 'Mobil ilovalar qanday yaratiladi?',
        'flutter_desc': 'Flutter va dasturlash yordamida mobil ilovalar yaratish jarayoni bilan tanishing.',
        'geometry_title': 'Geometrik shakllar',
        'geometry_desc': 'Uchburchak, kvadrat, doira va boshqa shakllarni kundalik hayotdan misollar orqali o‘rganing.',
        'engineering_title': 'Muhandislik va ixtirolar',
        'engineering_desc': 'Insonlar yaratgan foydali ixtirolar va muhandislik yechimlari haqida bilib oling.',
        'art_title': 'Rasm chizishni o‘rganamiz',
        'art_desc': 'Oddiy shakllardan foydalanib rasm chizish va tasavvurni rivojlantirish.',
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
        'not_found_hint': 'Выберите другое направление или измените запрос.',
        'minutes': 'минут',
        'beginner': 'Начальный',
        'intermediate': 'Средний',
        'save': 'Сохранить',
        'saved_status': 'Сохранено',
        'watched_status': 'Просмотрено',
        'watch_video': 'Смотреть видео',
        'video_coming_soon':
            'Источник этого видео пока не подключён. Видео появится позже.',
        'clear_history': 'Очистить историю',
        'confirm_clear_history':
            'Вы действительно хотите очистить историю просмотренных видео?',
        'history_cleared': 'История просмотров очищена',
        'remove_from_history': 'Удалить из истории',
        'cancel': 'Отмена',
        'clear': 'Очистить',
        'video_info': 'О видео',
        'sample_notice': 'Пока это пример видеокаталога. Просмотр настоящих видео станет доступен после подключения источников.',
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
        'count': 'шт.',
        'python_title': 'Введение в программирование на Python',
        'python_desc': 'Узнайте, что такое программирование и как создать свою первую программу на Python.',
        'robot_title': 'Путешествие в мир робототехники',
        'robot_desc': 'Познакомьтесь с принципами работы роботов и их применением в повседневной жизни.',
        'math_title': 'Увлекательные секреты математики',
        'math_desc': 'Изучайте числа, логические задачи и математические правила повседневной жизни.',
        'space_title': 'Космос и планеты',
        'space_desc':
            'Интересные сведения о Солнечной системе, планетах и звёздах.',
        'nature_title': 'Берегите природу',
        'nature_desc':
            'Узнайте, как защищать окружающую среду и заботиться о природе.',
        'english_title': 'Первые английские слова',
        'english_desc': 'Изучайте английские слова и выражения, используемые в повседневной жизни.',
        'design_title': 'Дизайн и творчество',
        'design_desc': 'Развивайте творческое мышление с помощью цветов, форм и простых правил дизайна.',
        'science_title': 'Простые научные эксперименты',
        'science_desc': 'Познакомьтесь с безопасными экспериментами, помогающими понять явления природы.',
        'flutter_title': 'Как создаются мобильные приложения?',
        'flutter_desc': 'Познакомьтесь с созданием мобильных приложений с помощью Flutter и программирования.',
        'geometry_title': 'Геометрические фигуры',
        'geometry_desc': 'Изучайте треугольники, квадраты, круги и другие фигуры на примерах из жизни.',
        'engineering_title': 'Инженерия и изобретения',
        'engineering_desc':
            'Узнайте о полезных изобретениях и инженерных решениях.',
        'art_title': 'Учимся рисовать',
        'art_desc':
            'Развивайте воображение и учитесь рисовать с помощью простых форм.',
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
        'not_found_hint': 'Choose another category or change your search.',
        'minutes': 'minutes',
        'beginner': 'Beginner',
        'intermediate': 'Intermediate',
        'save': 'Save',
        'saved_status': 'Saved',
        'watched_status': 'Watched',
        'watch_video': 'Watch video',
        'video_coming_soon': 'A source for this video has not been connected yet. It will be added soon.',
        'clear_history': 'Clear history',
        'confirm_clear_history':
            'Do you want to clear the entire watched videos history?',
        'history_cleared': 'Watch history cleared',
        'remove_from_history': 'Remove from history',
        'cancel': 'Cancel',
        'clear': 'Clear',
        'video_info': 'About this video',
        'sample_notice': 'This is currently a sample video catalogue. Real video playback will be available after sources are connected.',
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
        'count': 'items',
        'python_title': 'Introduction to Python programming',
        'python_desc': 'Learn what programming is and how to create your first program using Python.',
        'robot_title': 'A journey into robotics',
        'robot_desc':
            'Discover how robots work and how they are used in everyday life.',
        'math_title': 'Interesting secrets of mathematics',
        'math_desc': 'Explore numbers, logic puzzles and mathematical rules in everyday life.',
        'space_title': 'Space and planets',
        'space_desc': 'Discover interesting facts about the Solar System, planets and stars.',
        'nature_title': 'Let’s protect nature',
        'nature_desc':
            'Learn how to protect the environment and care for nature.',
        'english_title': 'First English words',
        'english_desc':
            'Learn English words and phrases used in everyday life.',
        'design_title': 'Design and creativity',
        'design_desc': 'Develop creative thinking through colors, shapes and basic design principles.',
        'science_title': 'Simple science experiments',
        'science_desc':
            'Explore safe experiments that help explain natural phenomena.',
        'flutter_title': 'How are mobile apps created?',
        'flutter_desc': 'Discover how mobile applications are built with Flutter and programming.',
        'geometry_title': 'Geometric shapes',
        'geometry_desc': 'Learn about triangles, squares, circles and other shapes through everyday examples.',
        'engineering_title': 'Engineering and inventions',
        'engineering_desc': 'Learn about useful inventions and engineering solutions created by people.',
        'art_title': 'Let’s learn to draw',
        'art_desc':
            'Develop your imagination and learn to draw using simple shapes.',
      },
    };

    return translations[_language]?[key] ?? translations['uz']?[key] ?? key;
  }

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
      default:
        return tr('all');
    }
  }

  String _videoText(Map<String, dynamic> video, String field) {
    final languageField = '${field}_$_language';
    final uzbekField = '${field}_uz';

    return (video[languageField] ?? video[uzbekField]).toString();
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
  ];

  final List<Map<String, dynamic>> _videos = [
    {
      'id': 'python_01',
      'title_uz': 'Python dasturlashga kirish',
      'title_ru': 'Введение в программирование на Python',
      'title_en': 'Introduction to Python programming',
      'description_uz': 'Dasturlash nima ekanini va Python yordamida ilk dasturingizni qanday yaratishni o‘rganing.',
      'description_ru': 'Узнайте, что такое программирование и как создать свою первую программу на Python.',
      'description_en': 'Learn what programming is and how to create your first program using Python.',
      'category': 'it',
      'age': '13_16',
      'duration': 12,
      'level': 'beginner',
      'icon': Icons.code_rounded,
      'color': Color(0xFF3468F5),
      'videoUrl': '',
    },
    {
      'id': 'robotics_01',
      'title_uz': 'Robototexnika olamiga sayohat',
      'title_ru': 'Путешествие в мир робототехники',
      'title_en': 'A journey into robotics',
      'description_uz': 'Robotlar qanday ishlashi va ularning kundalik hayotdagi vazifalari bilan tanishing.',
      'description_ru': 'Познакомьтесь с принципами работы роботов и их применением в повседневной жизни.',
      'description_en':
          'Discover how robots work and how they are used in everyday life.',
      'category': 'engineering',
      'age': '9_12',
      'duration': 10,
      'level': 'beginner',
      'icon': Icons.smart_toy_rounded,
      'color': Color(0xFF0D9488),
      'videoUrl': '',
    },
    {
      'id': 'math_01',
      'title_uz': 'Matematikaning qiziqarli sirlari',
      'title_ru': 'Увлекательные секреты математики',
      'title_en': 'Interesting secrets of mathematics',
      'description_uz': 'Sonlar, mantiqiy savollar va kundalik hayotdagi matematik qoidalarni o‘rganing.',
      'description_ru': 'Изучайте числа, логические задачи и математические правила повседневной жизни.',
      'description_en': 'Explore numbers, logic puzzles and mathematical rules in everyday life.',
      'category': 'math',
      'age': '9_12',
      'duration': 9,
      'level': 'beginner',
      'icon': Icons.calculate_rounded,
      'color': Color(0xFF7C3AED),
      'videoUrl': '',
    },
    {
      'id': 'space_01',
      'title_uz': 'Koinot va sayyoralar',
      'title_ru': 'Космос и планеты',
      'title_en': 'Space and planets',
      'description_uz': 'Quyosh tizimi, sayyoralar va yulduzlar haqida qiziqarli ma’lumotlar.',
      'description_ru':
          'Интересные сведения о Солнечной системе, планетах и звёздах.',
      'description_en': 'Discover interesting facts about the Solar System, planets and stars.',
      'category': 'science',
      'age': '6_8',
      'duration': 8,
      'level': 'beginner',
      'icon': Icons.rocket_launch_rounded,
      'color': Color(0xFF2563EB),
      'videoUrl': '',
    },
    {
      'id': 'nature_01',
      'title_uz': 'Tabiatni asraylik',
      'title_ru': 'Берегите природу',
      'title_en': 'Let’s protect nature',
      'description_uz': 'Atrof-muhitni muhofaza qilish va tabiatga g‘amxo‘rlik qilishni o‘rganing.',
      'description_ru':
          'Узнайте, как защищать окружающую среду и заботиться о природе.',
      'description_en':
          'Learn how to protect the environment and care for nature.',
      'category': 'nature',
      'age': '6_8',
      'duration': 7,
      'level': 'beginner',
      'icon': Icons.eco_rounded,
      'color': Color(0xFF16A34A),
      'videoUrl': '',
    },
    {
      'id': 'english_01',
      'title_uz': 'Ingliz tilidagi ilk so‘zlar',
      'title_ru': 'Первые английские слова',
      'title_en': 'First English words',
      'description_uz': 'Kundalik hayotda ishlatiladigan inglizcha so‘z va iboralarni o‘rganing.',
      'description_ru': 'Изучайте английские слова и выражения, используемые в повседневной жизни.',
      'description_en':
          'Learn English words and phrases used in everyday life.',
      'category': 'language',
      'age': '6_8',
      'duration': 11,
      'level': 'beginner',
      'icon': Icons.language_rounded,
      'color': Color(0xFFEA580C),
      'videoUrl': '',
    },
    {
      'id': 'design_01',
      'title_uz': 'Dizayn va ijodkorlik',
      'title_ru': 'Дизайн и творчество',
      'title_en': 'Design and creativity',
      'description_uz': 'Ranglar, shakllar va oddiy dizayn qoidalari orqali ijodiy fikrlashni rivojlantiring.',
      'description_ru': 'Развивайте творческое мышление с помощью цветов, форм и простых правил дизайна.',
      'description_en': 'Develop creative thinking through colors, shapes and basic design principles.',
      'category': 'art',
      'age': '9_12',
      'duration': 14,
      'level': 'beginner',
      'icon': Icons.palette_rounded,
      'color': Color(0xFFDB2777),
      'videoUrl': '',
    },
    {
      'id': 'science_01',
      'title_uz': 'Oddiy ilmiy tajribalar',
      'title_ru': 'Простые научные эксперименты',
      'title_en': 'Simple science experiments',
      'description_uz': 'Tabiat hodisalarini tushunishga yordam beradigan xavfsiz tajribalar bilan tanishing.',
      'description_ru': 'Познакомьтесь с безопасными экспериментами, помогающими понять явления природы.',
      'description_en':
          'Explore safe experiments that help explain natural phenomena.',
      'category': 'science',
      'age': '9_12',
      'duration': 13,
      'level': 'intermediate',
      'icon': Icons.science_rounded,
      'color': Color(0xFF0891B2),
      'videoUrl': '',
    },
    {
      'id': 'flutter_01',
      'title_uz': 'Mobil ilovalar qanday yaratiladi?',
      'title_ru': 'Как создаются мобильные приложения?',
      'title_en': 'How are mobile apps created?',
      'description_uz': 'Flutter va dasturlash yordamida mobil ilovalar yaratish jarayoni bilan tanishing.',
      'description_ru': 'Познакомьтесь с созданием мобильных приложений с помощью Flutter и программирования.',
      'description_en': 'Discover how mobile applications are built with Flutter and programming.',
      'category': 'it',
      'age': '13_16',
      'duration': 16,
      'level': 'intermediate',
      'icon': Icons.phone_android_rounded,
      'color': Color(0xFF4F46E5),
      'videoUrl': '',
    },
    {
      'id': 'geometry_01',
      'title_uz': 'Geometrik shakllar',
      'title_ru': 'Геометрические фигуры',
      'title_en': 'Geometric shapes',
      'description_uz': 'Uchburchak, kvadrat, doira va boshqa shakllarni kundalik hayotdan misollar orqali o‘rganing.',
      'description_ru': 'Изучайте треугольники, квадраты, круги и другие фигуры на примерах из жизни.',
      'description_en': 'Learn about triangles, squares, circles and other shapes through everyday examples.',
      'category': 'math',
      'age': '6_8',
      'duration': 6,
      'level': 'beginner',
      'icon': Icons.category_rounded,
      'color': Color(0xFF9333EA),
      'videoUrl': '',
    },
    {
      'id': 'engineering_01',
      'title_uz': 'Muhandislik va ixtirolar',
      'title_ru': 'Инженерия и изобретения',
      'title_en': 'Engineering and inventions',
      'description_uz': 'Insonlar yaratgan foydali ixtirolar va muhandislik yechimlari haqida bilib oling.',
      'description_ru':
          'Узнайте о полезных изобретениях и инженерных решениях.',
      'description_en': 'Learn about useful inventions and engineering solutions created by people.',
      'category': 'engineering',
      'age': '13_16',
      'duration': 15,
      'level': 'intermediate',
      'icon': Icons.precision_manufacturing_rounded,
      'color': Color(0xFF0F766E),
      'videoUrl': '',
    },
    {
      'id': 'art_01',
      'title_uz': 'Rasm chizishni o‘rganamiz',
      'title_ru': 'Учимся рисовать',
      'title_en': 'Let’s learn to draw',
      'description_uz': 'Oddiy shakllardan foydalanib rasm chizish va tasavvurni rivojlantirish.',
      'description_ru':
          'Развивайте воображение и учитесь рисовать с помощью простых форм.',
      'description_en':
          'Develop your imagination and learn to draw using simple shapes.',
      'category': 'art',
      'age': '6_8',
      'duration': 9,
      'level': 'beginner',
      'icon': Icons.brush_rounded,
      'color': Color(0xFFE11D48),
      'videoUrl': '',
    },
  ];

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
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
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

  Future<void> _openVideoPlayer(Map<String, dynamic> video) async {
    final videoUrl = (video['videoUrl'] ?? '').toString().trim();

    if (videoUrl.isEmpty) {
      _showMessage(tr('video_coming_soon'));
      return;
    }

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => VideoPlayerPage(
          title: _videoText(video, 'title'),
          videoUrl: videoUrl,
          videoId: video['id'] as String,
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

  List<Map<String, dynamic>> get _filteredVideos {
    final query = _searchController.text.trim().toLowerCase();

    return _videos.where((video) {
      final title = _videoText(video, 'title').toLowerCase();
      final description = _videoText(video, 'description').toLowerCase();
      final category = _categoryLabel(video['category'] as String)
          .toLowerCase();

      final matchesSearch =
          title.contains(query) ||
          description.contains(query) ||
          category.contains(query);

      final matchesAge = _selectedAge == 'all' || video['age'] == _selectedAge;

      final matchesCategory =
          _selectedCategory == 'all' || video['category'] == _selectedCategory;

      bool matchesTab = true;

      if (_selectedTab == 'saved') {
        matchesTab = _savedVideos.contains(video['id']);
      } else if (_selectedTab == 'watched') {
        matchesTab = _watchedVideos.contains(video['id']);
      }

      return matchesSearch && matchesAge && matchesCategory && matchesTab;
    }).toList();
  }

  Future<void> _showVideoDetails(Map<String, dynamic> video) async {
    final id = video['id'] as String;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final colors = Theme.of(sheetContext).colorScheme;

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
                        color: (video['color'] as Color).withValues(
                          alpha: 0.12,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        video['icon'] as IconData,
                        size: 64,
                        color: video['color'] as Color,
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
                          _categoryLabel(video['category'] as String),
                        ),
                        _detailChip(
                          Icons.people_outline,
                          _ageLabel(video['age'] as String),
                        ),
                        _detailChip(
                          Icons.schedule_outlined,
                          '${video['duration']} ${tr('minutes')}',
                        ),
                        _detailChip(
                          Icons.signal_cellular_alt,
                          tr(video['level'] as String),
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
                              tr('sample_notice'),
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

  Widget _buildVideoCard(Map<String, dynamic> video) {
    final colors = Theme.of(context).colorScheme;
    final id = video['id'] as String;
    final isSaved = _savedVideos.contains(id);
    final isWatched = _watchedVideos.contains(id);
    final videoColor = video['color'] as Color;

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
                    Icon(
                      video['icon'] as IconData,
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
                            _categoryLabel(video['category'] as String),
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
                      _ageLabel(video['age'] as String),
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
                          '${video['duration']} ${tr('minutes')}',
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
