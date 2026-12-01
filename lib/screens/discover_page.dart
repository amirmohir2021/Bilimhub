
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_localizations.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'all';
  final Set<String> _savedTopics = {};

  final List<Map<String, dynamic>> _items = [
    {
      'title': 'Dasturlashni boshlaymiz',
      'subtitle': 'O‘z dasturingni yaratishga ilk qadam',
      'category': 'it',
      'icon': Icons.code_rounded,
      'color': Color(0xFF3468F5),
      'tag': 'Yangi boshlovchilar',
    },
    {
      'title': 'Robototexnika olami',
      'subtitle': 'Robotlar qanday ishlashini o‘rgan',
      'category': 'robotics',
      'icon': Icons.smart_toy_rounded,
      'color': Color(0xFF8B5CF6),
      'tag': 'Texnologiya',
    },
    {
      'title': 'Matematik jumboqlar',
      'subtitle': 'Mantiqiy fikrlashni rivojlantir',
      'category': 'math',
      'icon': Icons.calculate_rounded,
      'color': Color(0xFF0D9488),
      'tag': 'Mantiq',
    },
    {
      'title': 'Tabiat sirlarini o‘rgan',
      'subtitle': 'Atrofimizdagi dunyoni kashf et',
      'category': 'science',
      'icon': Icons.eco_rounded,
      'color': Color(0xFF16A34A),
      'tag': 'Fan va tabiat',
    },
    {
      'title': 'Ijodiy dizayn',
      'subtitle': 'Tasavvuringni ijod orqali namoyon et',
      'category': 'art',
      'icon': Icons.palette_rounded,
      'color': Color(0xFFEC4899),
      'tag': 'Ijodkorlik',
    },
    {
      'title': 'Sport va salomatlik',
      'subtitle': 'Faol hayot va foydali odatlar',
      'category': 'sport',
      'icon': Icons.sports_soccer_rounded,
      'color': Color(0xFFF59E0B),
      'tag': 'Faollik',
    },
    {
      'title': 'Kitoblar olami',
      'subtitle': 'Yangi hikoyalar va bilimlar',
      'category': 'books',
      'icon': Icons.menu_book_rounded,
      'color': Color(0xFFEA580C),
      'tag': 'Mutolaa',
    },
  ];

  String get _language => AppLocalizations.language;

  String tr(String uz, String ru, String en) {
    if (_language == 'Русский') return ru;
    if (_language == 'English') return en;
    return uz;
  }

  @override
  void initState() {
    super.initState();
    _loadSavedTopics();
  }

  Future<void> _loadSavedTopics() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _savedTopics.addAll(
        prefs.getStringList('discoveredTopics') ?? [],
      );
    });
  }

  Future<void> _toggleSaved(String title) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      if (_savedTopics.contains(title)) {
        _savedTopics.remove(title);
      } else {
        _savedTopics.add(title);
      }
    });

    await prefs.setStringList(
      'discoveredTopics',
      _savedTopics.toList(),
    );
  }

  List<Map<String, dynamic>> get _filteredItems {
    final query = _searchController.text.trim().toLowerCase();

    return _items.where((item) {
      final matchesCategory = _selectedCategory == 'all' ||
          item['category'] == _selectedCategory;

      final matchesSearch =
          item['title'].toString().toLowerCase().contains(query) ||
              item['subtitle'].toString().toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _showDetails(Map<String, dynamic> item) {
    final title = item['title'] as String;
    final color = item['color'] as Color;
    final isSaved = _savedTopics.contains(title);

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
            final saved = _savedTopics.contains(title);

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
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item['subtitle'] as String,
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
                        await _toggleSaved(title);
                        refreshSheet(() {});
                      },
                      icon: Icon(
                        saved ? Icons.bookmark : Icons.bookmark_add_outlined,
                      ),
                      label: Text(
                        saved
                            ? tr('Saqlangan', 'Сохранено', 'Saved')
                            : tr(
                          'Qiziqishlarimga qo‘shish',
                          'Добавить в интересы',
                          'Add to my interests',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (isSaved && !saved)
                    Text(
                      tr(
                        'Mavzu saqlanganlar ro‘yxatidan olib tashlandi.',
                        'Тема удалена из сохранённых.',
                        'Topic removed from saved items.',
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

    final categories = [
      {
        'id': 'all',
        'name': tr('Barchasi', 'Все', 'All'),
      },
      {
        'id': 'it',
        'name': tr('IT', 'IT', 'IT'),
      },
      {
        'id': 'robotics',
        'name': tr('Robototexnika', 'Робототехника', 'Robotics'),
      },
      {
        'id': 'math',
        'name': tr('Matematika', 'Математика', 'Math'),
      },
      {
        'id': 'science',
        'name': tr('Fan', 'Наука', 'Science'),
      },
      {
        'id': 'art',
        'name': tr('San’at', 'Искусство', 'Art'),
      },
      {
        'id': 'sport',
        'name': tr('Sport', 'Спорт', 'Sport'),
      },
      {
        'id': 'books',
        'name': tr('Kitoblar', 'Книги', 'Books'),
      },
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          tr('Kashfiyot', 'Открытия', 'Discover'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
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
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final id = category['id']!;
                  final selected = _selectedCategory == id;

                  return ChoiceChip(
                    label: Text(category['name']!),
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
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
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
            const SizedBox(height: 14),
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
                final title = item['title'] as String;
                final saved = _savedTopics.contains(title);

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
                    onTap: () => _showDetails(item),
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
                                  item['subtitle'] as String,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  item['tag'] as String,
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            saved
                                ? Icons.bookmark_rounded
                                : Icons.arrow_forward_ios_rounded,
                            color: saved ? colors.primary : colors.onSurfaceVariant,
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
