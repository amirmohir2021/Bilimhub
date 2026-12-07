import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_localizations.dart';

import 'discovery_project_page.dart';
import 'saved_topics_page.dart';
import 'reading_library_page.dart';
import 'video_library_page.dart';

class DiscoverPage extends StatefulWidget {
  final int refreshToken;

  const DiscoverPage({super.key, this.refreshToken = 0});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'all';

  final Set<String> _savedTopics = {};
  final Set<String> _watchLaterTopics = {};
  final List<String> _historyTopics = [];
  final Set<String> _interestCategories = {};
  final Set<String> _interestTopics = {};

  String _customInterest = '';

  bool _isLoadingData = false;

  String get _language {
    final language = AppLocalizations.language;

    if (language == 'Русский') return 'ru';
    if (language == 'English') return 'en';

    return 'uz';
  }

  String tr(String uz, String ru, String en) {
    if (_language == 'ru') return ru;
    if (_language == 'en') return en;
    return uz;
  }

  final List<Map<String, dynamic>> _items = [
    {
      'id': 'python',
      'saveKey': 'Dasturlashni boshlaymiz',
      'category': 'it',
      'title': {
        'uz': 'Dasturlashni boshlaymiz',
        'ru': 'Начинаем программировать',
        'en': 'Start programming',
      },
      'subtitle': {
        'uz': 'Python va dasturlash asoslarini o‘rgan',
        'ru': 'Изучай Python и основы программирования',
        'en': 'Learn Python and programming basics',
      },
      'tag': {
        'uz': 'Yangi boshlovchilar',
        'ru': 'Для начинающих',
        'en': 'For beginners',
      },
      'keywords': [
        'Dasturlash va IT',
        'Python',
        'Flutter',
        'Web dasturlash',
        'Sun’iy intellekt',
        'Kiberxavfsizlik',
        'O‘yin yaratish',
      ],
      'icon': Icons.code_rounded,
      'color': const Color(0xFF3468F5),
    },
    {
      'id': 'robotics',
      'saveKey': 'Robototexnika olami',
      'category': 'it',
      'title': {
        'uz': 'Robototexnika olami',
        'ru': 'Мир робототехники',
        'en': 'World of robotics',
      },
      'subtitle': {
        'uz': 'Robotlar va aqlli qurilmalar qanday ishlashini o‘rgan',
        'ru': 'Узнай, как работают роботы и умные устройства',
        'en': 'Discover how robots and smart devices work',
      },
      'tag': {'uz': 'Texnologiya', 'ru': 'Технологии', 'en': 'Technology'},
      'keywords': [
        'Dasturlash va IT',
        'Robototexnika',
        'Muhandislik va texnika',
        'Elektronika',
        'Avtomatlashtirish',
        'Ixtirochilik',
      ],
      'icon': Icons.smart_toy_rounded,
      'color': const Color(0xFF8B5CF6),
    },
    {
      'id': 'math',
      'saveKey': 'Matematik jumboqlar',
      'category': 'math',
      'title': {
        'uz': 'Matematik jumboqlar',
        'ru': 'Математические загадки',
        'en': 'Math puzzles',
      },
      'subtitle': {
        'uz': 'Mantiqiy fikrlash va hisoblash qobiliyatini rivojlantir',
        'ru': 'Развивай логику и навыки вычисления',
        'en': 'Develop logical thinking and calculation skills',
      },
      'tag': {'uz': 'Mantiq', 'ru': 'Логика', 'en': 'Logic'},
      'keywords': [
        'Matematika va mantiq',
        'Algebra',
        'Geometriya',
        'Mantiqiy masalalar',
        'Olimpiadalar',
        'Statistika',
        'Moliyaviy savodxonlik',
      ],
      'icon': Icons.calculate_rounded,
      'color': const Color(0xFF0D9488),
    },
    {
      'id': 'science',
      'saveKey': 'Tabiat sirlarini o‘rgan',
      'category': 'science',
      'title': {
        'uz': 'Tabiat sirlarini o‘rgan',
        'ru': 'Открой тайны природы',
        'en': 'Discover nature',
      },
      'subtitle': {
        'uz': 'Fizika, kimyo va biologiya olamiga sayohat qil',
        'ru': 'Путешествуй в мир физики, химии и биологии',
        'en': 'Explore physics, chemistry and biology',
      },
      'tag': {
        'uz': 'Fan va tadqiqot',
        'ru': 'Наука и исследования',
        'en': 'Science and research',
      },
      'keywords': [
        'Fan va tadqiqot',
        'Fizika',
        'Kimyo',
        'Biologiya',
        'Astronomiya',
        'Ekologiya',
        'Tajriba va tadqiqotlar',
      ],
      'icon': Icons.science_rounded,
      'color': const Color(0xFF16A34A),
    },
    {
      'id': 'art',
      'saveKey': 'Ijodiy dizayn',
      'category': 'art',
      'title': {
        'uz': 'Ijodiy dizayn',
        'ru': 'Творческий дизайн',
        'en': 'Creative design',
      },
      'subtitle': {
        'uz': 'Tasavvuringni rasm, dizayn va animatsiya orqali namoyon et',
        'ru': 'Выражай себя через рисунок, дизайн и анимацию',
        'en': 'Express yourself through drawing, design and animation',
      },
      'tag': {'uz': 'Ijodkorlik', 'ru': 'Творчество', 'en': 'Creativity'},
      'keywords': [
        'San’at va dizayn',
        'Rasm chizish',
        'Grafik dizayn',
        'UI/UX dizayn',
        '3D modellashtirish',
        'Animatsiya',
        'Fotografiya',
      ],
      'icon': Icons.palette_rounded,
      'color': const Color(0xFFEC4899),
    },
    {
      'id': 'music',
      'saveKey': 'Musiqa va ijod',
      'category': 'music',
      'title': {
        'uz': 'Musiqa va ijod',
        'ru': 'Музыка и творчество',
        'en': 'Music and creativity',
      },
      'subtitle': {
        'uz': 'Musiqa, raqs va sahna san’atini kashf et',
        'ru': 'Открой для себя музыку, танцы и сценическое искусство',
        'en': 'Explore music, dance and performing arts',
      },
      'tag': {'uz': 'Ijod', 'ru': 'Творчество', 'en': 'Creative arts'},
      'keywords': [
        'Musiqa va ijod',
        'Qo‘shiq aytish',
        'Musiqa asboblari',
        'Musiqa yaratish',
        'Raqs',
        'Teatr',
        'Aktyorlik',
        'Ijodiy yozuv',
      ],
      'icon': Icons.music_note_rounded,
      'color': const Color(0xFFDB2777),
    },
    {
      'id': 'language',
      'saveKey': 'Til va adabiyot',
      'category': 'language',
      'title': {
        'uz': 'Til va adabiyot',
        'ru': 'Языки и литература',
        'en': 'Languages and literature',
      },
      'subtitle': {
        'uz': 'Yangi tillar, hikoyalar va adabiyot olamini o‘rgan',
        'ru': 'Изучай новые языки, рассказы и литературу',
        'en': 'Explore new languages, stories and literature',
      },
      'tag': {
        'uz': 'Bilim va mutolaa',
        'ru': 'Знания и чтение',
        'en': 'Learning and reading',
      },
      'keywords': [
        'Til va adabiyot',
        'O‘zbek tili',
        'Ingliz tili',
        'Rus tili',
        'Boshqa tillar',
        'Kitob o‘qish',
        'She’riyat',
        'Hikoya yozish',
      ],
      'icon': Icons.menu_book_rounded,
      'color': const Color(0xFFEA580C),
    },
    {
      'id': 'sport',
      'saveKey': 'Sport va salomatlik',
      'category': 'sport',
      'title': {
        'uz': 'Sport va salomatlik',
        'ru': 'Спорт и здоровье',
        'en': 'Sport and health',
      },
      'subtitle': {
        'uz': 'Faol hayot, sport va foydali odatlarni o‘rgan',
        'ru': 'Изучай активный образ жизни, спорт и полезные привычки',
        'en': 'Explore active living, sports and healthy habits',
      },
      'tag': {'uz': 'Faollik', 'ru': 'Активность', 'en': 'Activity'},
      'keywords': [
        'Sport va salomatlik',
        'Futbol',
        'Shaxmat',
        'Suzish',
        'Kurash',
        'Gimnastika',
        'Yugurish',
        'Sog‘lom turmush',
      ],
      'icon': Icons.sports_soccer_rounded,
      'color': const Color(0xFFF59E0B),
    },
    {
      'id': 'engineering',
      'saveKey': 'Muhandislik va texnika',
      'category': 'engineering',
      'title': {
        'uz': 'Muhandislik va texnika',
        'ru': 'Инженерия и техника',
        'en': 'Engineering and technology',
      },
      'subtitle': {
        'uz': 'Qurilmalar, mexanizmlar va yangi ixtirolarni o‘rgan',
        'ru': 'Изучай устройства, механизмы и новые изобретения',
        'en': 'Explore devices, mechanisms and inventions',
      },
      'tag': {
        'uz': 'Ixtirochilik',
        'ru': 'Изобретательство',
        'en': 'Invention',
      },
      'keywords': [
        'Muhandislik va texnika',
        'Elektronika',
        'Mexanika',
        'Qurilish',
        '3D loyihalash',
        'Avtomatlashtirish',
        'Ixtirochilik',
      ],
      'icon': Icons.precision_manufacturing_rounded,
      'color': const Color(0xFF6366F1),
    },
    {
      'id': 'business',
      'saveKey': 'Biznes va tadbirkorlik',
      'category': 'business',
      'title': {
        'uz': 'Biznes va tadbirkorlik',
        'ru': 'Бизнес и предпринимательство',
        'en': 'Business and entrepreneurship',
      },
      'subtitle': {
        'uz': 'G‘oya yaratish, rejalashtirish va moliyaviy bilimlarni o‘rgan',
        'ru': 'Изучай идеи, планирование и финансовую грамотность',
        'en': 'Explore ideas, planning and financial literacy',
      },
      'tag': {
        'uz': 'Kelajak ko‘nikmalari',
        'ru': 'Навыки будущего',
        'en': 'Future skills',
      },
      'keywords': [
        'Biznes va tadbirkorlik',
        'Biznes g‘oyalar',
        'Marketing',
        'Boshqaruv',
        'Moliya',
        'Savdo',
        'Loyiha boshqaruvi',
      ],
      'icon': Icons.business_center_rounded,
      'color': const Color(0xFF0891B2),
    },
    {
      'id': 'nature',
      'saveKey': 'Tabiat va hayvonot',
      'category': 'nature',
      'title': {
        'uz': 'Tabiat va hayvonot',
        'ru': 'Природа и животный мир',
        'en': 'Nature and wildlife',
      },
      'subtitle': {
        'uz': 'O‘simliklar, hayvonlar va sayyoramiz haqida bilib ol',
        'ru': 'Узнавай о растениях, животных и нашей планете',
        'en': 'Learn about plants, animals and our planet',
      },
      'tag': {'uz': 'Tabiat', 'ru': 'Природа', 'en': 'Nature'},
      'keywords': [
        'Tabiat va hayvonot',
        'O‘simliklar',
        'Hayvonlar',
        'Tabiatni asrash',
        'Geografiya',
        'Sayohat',
        'Qishloq xo‘jaligi',
      ],
      'icon': Icons.nature_rounded,
      'color': const Color(0xFF16A34A),
    },
    {
      'id': 'society',
      'saveKey': 'Jamiyat va inson',
      'category': 'society',
      'title': {
        'uz': 'Jamiyat va inson',
        'ru': 'Общество и человек',
        'en': 'Society and people',
      },
      'subtitle': {
        'uz': 'Tarix, muloqot va jamoada ishlash ko‘nikmalarini rivojlantir',
        'ru': 'Развивай знания истории, общения и командной работы',
        'en': 'Develop history, communication and teamwork skills',
      },
      'tag': {
        'uz': 'Insoniy ko‘nikmalar',
        'ru': 'Личные навыки',
        'en': 'People skills',
      },
      'keywords': [
        'Jamiyat va inson',
        'Psixologiya',
        'Tarix',
        'Huquq',
        'Yetakchilik',
        'Muloqot',
        'Jamoaviy ish',
        'Ko‘ngillilik',
      ],
      'icon': Icons.people_alt_rounded,
      'color': const Color(0xFF7C3AED),
    },
    {
      'id': 'life',
      'saveKey': 'Hayotiy ko‘nikmalar',
      'category': 'life',
      'title': {
        'uz': 'Hayotiy ko‘nikmalar',
        'ru': 'Жизненные навыки',
        'en': 'Life skills',
      },
      'subtitle': {
        'uz': 'Kundalik hayotda kerak bo‘ladigan foydali ko‘nikmalarni o‘rgan',
        'ru': 'Изучай полезные навыки для повседневной жизни',
        'en': 'Learn useful skills for everyday life',
      },
      'tag': {
        'uz': 'Amaliy bilim',
        'ru': 'Практические знания',
        'en': 'Practical skills',
      },
      'keywords': [
        'Hayotiy ko‘nikmalar',
        'Pazandachilik',
        'Tikuvchilik',
        'Uy ishlari',
        'Vaqtni boshqarish',
        'Birinchi yordam',
        'Kundalik ko‘nikmalar',
      ],
      'icon': Icons.lightbulb_rounded,
      'color': const Color(0xFFCA8A04),
    },
  ];

  final List<Map<String, String>> _categories = [
    {'id': 'all', 'uz': 'Barchasi', 'ru': 'Все', 'en': 'All'},
    {'id': 'it', 'uz': 'IT', 'ru': 'IT', 'en': 'IT'},
    {'id': 'math', 'uz': 'Matematika', 'ru': 'Математика', 'en': 'Math'},
    {'id': 'science', 'uz': 'Fan', 'ru': 'Наука', 'en': 'Science'},
    {'id': 'art', 'uz': 'San’at', 'ru': 'Искусство', 'en': 'Art'},
    {'id': 'music', 'uz': 'Musiqa', 'ru': 'Музыка', 'en': 'Music'},
    {'id': 'language', 'uz': 'Tillar', 'ru': 'Языки', 'en': 'Languages'},
    {'id': 'sport', 'uz': 'Sport', 'ru': 'Спорт', 'en': 'Sport'},
    {
      'id': 'engineering',
      'uz': 'Muhandislik',
      'ru': 'Инженерия',
      'en': 'Engineering',
    },
    {'id': 'business', 'uz': 'Biznes', 'ru': 'Бизнес', 'en': 'Business'},
    {'id': 'nature', 'uz': 'Tabiat', 'ru': 'Природа', 'en': 'Nature'},
    {'id': 'society', 'uz': 'Jamiyat', 'ru': 'Общество', 'en': 'Society'},
    {'id': 'life', 'uz': 'Hayotiy', 'ru': 'Жизнь', 'en': 'Life skills'},
  ];

  String _text(Map<String, dynamic> item, String field) {
    final values = item[field] as Map<String, String>;
    return values[_language] ?? values['uz']!;
  }

  String _normalize(String value) {
    return value.toLowerCase().trim();
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(covariant DiscoverPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.refreshToken != widget.refreshToken) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    if (_isLoadingData) return;

    _isLoadingData = true;

    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      final saved = prefs.getStringList('discoveredTopics') ?? [];
      final watchLater = prefs.getStringList('watchLaterTopics') ?? [];
      final history = prefs.getStringList('discoveryHistory') ?? [];
      final categories = prefs.getStringList('interestCategories') ?? [];
      final topics = prefs.getStringList('interestTopics') ?? [];
      final customInterest = prefs.getString('customInterest') ?? '';

      setState(() {
        _savedTopics
          ..clear()
          ..addAll(saved);

        _watchLaterTopics
          ..clear()
          ..addAll(watchLater);

        _historyTopics
          ..clear()
          ..addAll(history);

        _interestCategories
          ..clear()
          ..addAll(categories);

        _interestTopics
          ..clear()
          ..addAll(topics);

        _customInterest = customInterest;
      });
    } catch (error, stackTrace) {
      debugPrint('DiscoverPage ma’lumotlarini yuklashda xato: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isLoadingData = false;
    }
  }

  Future<void> _refreshSavedTopics() async {
    await _loadData();
  }

  void _showStorageError() {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(
            'Ma’lumotni saqlashda xatolik yuz berdi. Qayta urinib ko‘ring.',
            'Не удалось сохранить данные. Попробуйте ещё раз.',
            'Could not save the data. Please try again.',
          ),
        ),
      ),
    );
  }

  int _recommendationScore(Map<String, dynamic> item) {
    int score = 0;

    final categoryNames = item['keywords'] as List<String>;
    final selectedCategory = item['category'] as String;

    if (_interestCategories.contains(selectedCategory)) {
      score += 3;
    }

    for (final interest in _interestCategories) {
      if (categoryNames.any(
        (keyword) => _normalize(keyword) == _normalize(interest),
      )) {
        score += 2;
      }
    }

    for (final topic in _interestTopics) {
      if (categoryNames.any(
        (keyword) => _normalize(keyword) == _normalize(topic),
      )) {
        score += 5;
      }
    }

    if (_customInterest.trim().isNotEmpty) {
      final custom = _normalize(_customInterest);

      if (categoryNames.any(
        (keyword) =>
            _normalize(keyword).contains(custom) ||
            custom.contains(_normalize(keyword)),
      )) {
        score += 3;
      }
    }

    return score;
  }

  List<Map<String, dynamic>> get _filteredItems {
    final query = _normalize(_searchController.text);

    final result = _items.where((item) {
      final matchesCategory =
          _selectedCategory == 'all' || item['category'] == _selectedCategory;

      final searchableText = [
        _text(item, 'title'),
        _text(item, 'subtitle'),
        _text(item, 'tag'),
        ...item['keywords'] as List<String>,
      ].join(' ').toLowerCase();

      final matchesSearch = query.isEmpty || searchableText.contains(query);

      return matchesCategory && matchesSearch;
    }).toList();

    result.sort((a, b) {
      return _recommendationScore(b).compareTo(_recommendationScore(a));
    });

    return result;
  }

  bool _isSaved(Map<String, dynamic> item) {
    return _savedTopics.contains(item['saveKey']);
  }

  bool _isWatchLater(Map<String, dynamic> item) {
    return _watchLaterTopics.contains(item['saveKey']);
  }

  Future<void> _toggleWatchLater(Map<String, dynamic> item) async {
    final key = item['saveKey'] as String;

    try {
      final prefs = await SharedPreferences.getInstance();

      final updated = Set<String>.from(_watchLaterTopics);

      if (updated.contains(key)) {
        updated.remove(key);
      } else {
        updated.add(key);
      }

      final success = await prefs.setStringList(
        'watchLaterTopics',
        updated.toList(),
      );

      if (!success) {
        throw StateError('watchLaterTopics saqlanmadi');
      }

      if (!mounted) return;

      setState(() {
        _watchLaterTopics
          ..clear()
          ..addAll(updated);
      });
    } catch (error, stackTrace) {
      debugPrint('Keyinroq ko‘rish ro‘yxatini saqlashda xato: $error');
      debugPrintStack(stackTrace: stackTrace);
      _showStorageError();
    }
  }

  Future<void> _recordHistory(Map<String, dynamic> item) async {
    final key = item['saveKey'] as String;

    try {
      final prefs = await SharedPreferences.getInstance();

      final updated = <String>[
        key,
        ..._historyTopics.where((topic) => topic != key),
      ].take(100).toList();

      final success = await prefs.setStringList('discoveryHistory', updated);

      if (!success) {
        throw StateError('discoveryHistory saqlanmadi');
      }

      if (!mounted) return;

      setState(() {
        _historyTopics
          ..clear()
          ..addAll(updated);
      });
    } catch (error, stackTrace) {
      debugPrint('Ko‘rish tarixini saqlashda xato: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _toggleSaved(Map<String, dynamic> item) async {
    final key = item['saveKey'] as String;

    try {
      final prefs = await SharedPreferences.getInstance();

      final updated = Set<String>.from(_savedTopics);

      if (updated.contains(key)) {
        updated.remove(key);
      } else {
        updated.add(key);
      }

      final success = await prefs.setStringList(
        'discoveredTopics',
        updated.toList(),
      );

      if (!success) {
        throw StateError('discoveredTopics saqlanmadi');
      }

      if (!mounted) return;

      setState(() {
        _savedTopics
          ..clear()
          ..addAll(updated);
      });
    } catch (error, stackTrace) {
      debugPrint('Saqlangan mavzularni yozishda xato: $error');
      debugPrintStack(stackTrace: stackTrace);
      _showStorageError();
    }
  }

  Future<void> _showDetails(Map<String, dynamic> item) async {
    await _recordHistory(item);

    if (!mounted) return;

    final color = item['color'] as Color;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, refreshSheet) {
            final saved = _isSaved(item);
            final watchLater = _isWatchLater(item);

            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      item['icon'] as IconData,
                      color: color,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _text(item, 'title'),
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _text(item, 'subtitle'),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tr(
                      'Bu yo‘nalishni o‘rganish orqali yangi bilim va ko‘nikmalarni kashf qilishing mumkin.',
                      'Изучая это направление, ты сможешь открыть новые знания и навыки.',
                      'Explore this topic to discover new knowledge and skills.',
                    ),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        await _toggleSaved(item);

                        if (context.mounted) {
                          refreshSheet(() {});
                        }
                      },
                      icon: Icon(
                        saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_add_outlined,
                      ),
                      label: Text(
                        saved
                            ? tr('Saqlangan', 'Сохранено', 'Saved')
                            : tr(
                                'Qiziqishlarimga qo‘shish',
                                'Добавить в сохранённое',
                                'Add to saved topics',
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await _toggleWatchLater(item);

                        if (context.mounted) {
                          refreshSheet(() {});
                        }
                      },
                      icon: Icon(
                        watchLater
                            ? Icons.bookmark_remove_outlined
                            : Icons.watch_later_outlined,
                      ),
                      label: Text(
                        watchLater
                            ? tr(
                                'Keyinroq ko‘rish ro‘yxatidan olish',
                                'Убрать из списка «Посмотреть позже»',
                                'Remove from Watch Later',
                              )
                            : tr(
                                'Keyinroq ko‘rish',
                                'Посмотреть позже',
                                'Watch Later',
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final items = _filteredItems;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          tr('Kashfiyot', 'Открытия', 'Discover'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: tr('Mening kutubxonam', 'Моя библиотека', 'My library'),
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      SavedTopicsPage(items: _items, language: _language),
                ),
              );

              await _refreshSavedTopics();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3468F5), Color(0xFF7048E8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.explore_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tr(
                      'Yangi olamlarni kashf et!',
                      'Открывай новые миры!',
                      'Discover new worlds!',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'Qiziqishlaringni izla, yangi g‘oyalarni top va o‘zingni rivojlantir.',
                      'Ищи интересы, находи новые идеи и развивайся.',
                      'Find your interests, explore new ideas and grow.',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Amaliy loyihalar bo‘limi
            Card(
              elevation: 0,
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DiscoveryProjectsPage(),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFF16A34A)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.science_rounded,
                          color: Color(0xFF16A34A),
                          size: 29,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(
                                'Amaliy loyihalar',
                                'Практические проекты',
                                'Hands-on projects',
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              tr(
                                'Tajriba o‘tkaz, dastur yarat va yangi g‘oyalarni sinab ko‘r.',
                                'Проводите опыты, создавайте программы и проверяйте идеи.',
                                'Experiment, code and bring your ideas to life.',
                              ),
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 17,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Kitobxonlik bo‘limi
            Card(
              elevation: 0,
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ReadingLibraryPage(),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEA580C)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          color: Color(0xFFEA580C),
                          size: 29,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('Kitobxonlik', 'Чтение', 'Reading library'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              tr(
                                'Kitoblarni kashf et, o‘qish ro‘yxatini tuz va o‘qiganlaringni belgilab bor.',
                                'Открывай книги, составляй список чтения и отмечай прочитанное.',
                                'Discover books, build your reading list and track what you have read.',
                              ),
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 17,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Video kutubxonasi bo‘limi
            Card(
              elevation: 0,
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const VideoLibraryPage()),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDC2626)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.play_circle_fill_rounded,
                          color: Color(0xFFDC2626),
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(
                                'Video kutubxonasi',
                                'Видеотека',
                                'Video library',
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              tr(
                                'Ta’limiy videolarni kashf et, saqla va ko‘rish tarixingni kuzat.',
                                'Открывай обучающие видео, сохраняй их и следи за историей просмотров.',
                                'Discover educational videos, save them and track your viewing history.',
                              ),
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 17,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: tr(
                  'Mavzu yoki yo‘nalish qidirish...',
                  'Поиск темы или направления...',
                  'Search topics or categories...',
                ),
                prefixIcon: const Icon(Icons.search_rounded),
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
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              tr('Yo‘nalishlar', 'Направления', 'Categories'),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final id = category['id']!;
                  final selected = _selectedCategory == id;

                  return ChoiceChip(
                    label: Text(category[_language]!),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = id;
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr(
                      'Senga qiziqarli bo‘lishi mumkin',
                      'Может быть интересно',
                      'You might like',
                    ),
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '${items.length}',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Tanlangan qiziqishlar asosidagi tavsiyalar
            if (_interestCategories.isNotEmpty ||
                _interestTopics.isNotEmpty ||
                _customInterest.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  tr(
                    'Tavsiyalar tanlagan qiziqishlaring asosida saralandi.',
                    'Рекомендации отсортированы по выбранным интересам.',
                    'Recommendations are ranked using your selected interests.',
                  ),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),

            const SizedBox(height: 8),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 48,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        tr(
                          'Mos mavzu topilmadi',
                          'Подходящие темы не найдены',
                          'No matching topics found',
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...items.map((item) {
                final color = item['color'] as Color;
                final title = _text(item, 'title');
                final saved = _isSaved(item);
                final recommended = _recommendationScore(item) > 0;

                return Card(
                  color: colors.surface,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      _showDetails(item);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Icon(
                              item['icon'] as IconData,
                              color: color,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  _text(item, 'subtitle'),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      _text(item, 'tag'),
                                      style: TextStyle(
                                        color: color,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (recommended)
                                      Text(
                                        tr(
                                          'Senga mos',
                                          'Тебе подходит',
                                          'For you',
                                        ),
                                        style: TextStyle(
                                          color: colors.primary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            saved
                                ? Icons.bookmark_rounded
                                : Icons.arrow_forward_ios_rounded,
                            color: saved
                                ? colors.primary
                                : colors.onSurfaceVariant,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
