import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_localizations.dart';

class ReadingLibraryPage extends StatefulWidget {
  const ReadingLibraryPage({super.key});

  @override
  State<ReadingLibraryPage> createState() => _ReadingLibraryPageState();
}

class _ReadingLibraryPageState extends State<ReadingLibraryPage> {
  final TextEditingController _searchController = TextEditingController();

  final Set<String> _savedBooks = {};
  final Set<String> _completedBooks = {};

  String _selectedCategory = 'all';
  String _selectedTab = 'all';
  bool _isLoading = true;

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

  final List<Map<String, dynamic>> _books = [
    {
      'id': 'sariq_dev',
      'title': {
        'uz': 'Sariq devni minib',
        'ru': 'Верхом на жёлтом великане',
        'en': 'Riding the Yellow Giant',
      },
      'author': {
        'uz': 'Xudoyberdi To‘xtaboyev',
        'ru': 'Худойберди Тухтабоев',
        'en': 'Khudoyberdi Tokhtaboyev',
      },
      'description': {
        'uz': 'Hoshimjonning qiziqarli sarguzashtlari, uning orzulari va boshidan kechirgan kulgili voqealari haqida hikoya.',
        'ru': 'История о приключениях Хошимджона, его мечтах и забавных событиях, которые с ним происходят.',
        'en': 'A story about Hoshimjon’s adventures, dreams and the amusing events he experiences.',
      },
      'category': 'adventure',
      'age': '10+',
      'icon': Icons.auto_stories_rounded,
      'color': const Color(0xFF2563EB),
    },
    {
      'id': 'shum_bola',
      'title': {
        'uz': 'Shum bola',
        'ru': 'Озорник',
        'en': 'The Mischievous Boy',
      },
      'author': {
        'uz': 'G‘afur G‘ulom',
        'ru': 'Гафур Гулям',
        'en': 'Gafur Ghulam',
      },
      'description': {
        'uz': 'Shum bolaning sarguzashtlari orqali hayot, do‘stlik, topqirlik va insoniylik haqida hikoya qiluvchi asar.',
        'ru': 'Произведение о приключениях озорного мальчика, дружбе, находчивости и человечности.',
        'en': 'A story of a mischievous boy’s adventures, friendship, resourcefulness and humanity.',
      },
      'category': 'classic',
      'age': '12+',
      'icon': Icons.menu_book_rounded,
      'color': const Color(0xFFEA580C),
    },
    {
      'id': 'kichkina_shahzoda',
      'title': {
        'uz': 'Kichkina shahzoda',
        'ru': 'Маленький принц',
        'en': 'The Little Prince',
      },
      'author': {
        'uz': 'Antuan de Sent-Ekzyuperi',
        'ru': 'Антуан де Сент-Экзюпери',
        'en': 'Antoine de Saint-Exupéry',
      },
      'description': {
        'uz': 'Sayyoralar bo‘ylab sayohat qilgan kichkina shahzoda orqali do‘stlik, mehr, mas’uliyat va hayot qadri haqida hikoya.',
        'ru': 'История о дружбе, любви, ответственности и ценности жизни через путешествие маленького принца.',
        'en': 'A journey through planets exploring friendship, kindness, responsibility and the meaning of life.',
      },
      'category': 'classic',
      'age': '10+',
      'icon': Icons.star_rounded,
      'color': const Color(0xFF8B5CF6),
    },
    {
      'id': 'tom_soyer',
      'title': {
        'uz': 'Tom Soyerning sarguzashtlari',
        'ru': 'Приключения Тома Сойера',
        'en': 'The Adventures of Tom Sawyer',
      },
      'author': {'uz': 'Mark Tven', 'ru': 'Марк Твен', 'en': 'Mark Twain'},
      'description': {
        'uz': 'Tom Soyer va uning do‘stlari boshidan kechirgan sarguzashtlar, bolalik va do‘stlik haqidagi mashhur asar.',
        'ru': 'Известная история о приключениях Тома Сойера и его друзей, детстве и дружбе.',
        'en': 'A famous story about Tom Sawyer and his friends, childhood and friendship.',
      },
      'category': 'adventure',
      'age': '10+',
      'icon': Icons.explore_rounded,
      'color': const Color(0xFF0891B2),
    },
    {
      'id': 'robinzon',
      'title': {
        'uz': 'Robinzon Kruzo',
        'ru': 'Робинзон Крузо',
        'en': 'Robinson Crusoe',
      },
      'author': {
        'uz': 'Daniel Defo',
        'ru': 'Даниэль Дефо',
        'en': 'Daniel Defoe',
      },
      'description': {
        'uz': 'Kimsasiz orolda qolgan insonning tirishqoqligi, sabr-toqati va yashash uchun kurashi haqida sarguzasht asar.',
        'ru': 'Приключенческая история о настойчивости, терпении и борьбе за выживание на необитаемом острове.',
        'en': 'An adventure about perseverance, patience and survival on a deserted island.',
      },
      'category': 'adventure',
      'age': '12+',
      'icon': Icons.sailing_rounded,
      'color': const Color(0xFF0D9488),
    },
    {
      'id': 'otkan_kunlar',
      'title': {
        'uz': 'O‘tkan kunlar',
        'ru': 'Минувшие дни',
        'en': 'Bygone Days',
      },
      'author': {
        'uz': 'Abdulla Qodiriy',
        'ru': 'Абдулла Кадыри',
        'en': 'Abdulla Qodiriy',
      },
      'description': {
        'uz': 'O‘zbek adabiyotining mashhur romani. Asarda tarix, muhabbat, oila va jamiyat hayoti tasvirlanadi.',
        'ru': 'Известный роман узбекской литературы о любви, семье, истории и жизни общества.',
        'en': 'A renowned Uzbek novel exploring history, love, family and society.',
      },
      'category': 'classic',
      'age': '14+',
      'icon': Icons.history_edu_rounded,
      'color': const Color(0xFFB45309),
    },
    {
      'id': 'alpomish',
      'title': {'uz': 'Alpomish', 'ru': 'Алпамыш', 'en': 'Alpomish'},
      'author': {
        'uz': 'O‘zbek xalq dostoni',
        'ru': 'Узбекский народный эпос',
        'en': 'Uzbek folk epic',
      },
      'description': {
        'uz': 'Mardlik, vatanparvarlik, sadoqat va do‘stlik g‘oyalarini aks ettiruvchi mashhur xalq dostoni.',
        'ru': 'Известный народный эпос о мужестве, верности, дружбе и любви к родине.',
        'en': 'A famous folk epic about courage, loyalty, friendship and love for one’s homeland.',
      },
      'category': 'folklore',
      'age': '12+',
      'icon': Icons.shield_rounded,
      'color': const Color(0xFFDC2626),
    },
    {
      'id': 'zumrad_qimmat',
      'title': {
        'uz': 'Zumrad va Qimmat',
        'ru': 'Зумрад и Киммат',
        'en': 'Zumrad and Qimmat',
      },
      'author': {
        'uz': 'O‘zbek xalq ertagi',
        'ru': 'Узбекская народная сказка',
        'en': 'Uzbek folk tale',
      },
      'description': {
        'uz': 'Yaxshilik, mehnatsevarlik, mehribonlik va halollik haqida saboq beruvchi xalq ertagi.',
        'ru': 'Народная сказка, которая учит доброте, трудолюбию, отзывчивости и честности.',
        'en':
            'A folk tale teaching kindness, hard work, compassion and honesty.',
      },
      'category': 'folklore',
      'age': '7+',
      'icon': Icons.auto_awesome_rounded,
      'color': const Color(0xFFDB2777),
    },
    {
      'id': 'ikki_es hik',
      'title': {
        'uz': 'Ikki eshik orasi',
        'ru': 'Между двумя дверями',
        'en': 'Between Two Doors',
      },
      'author': {
        'uz': 'O‘tkir Hoshimov',
        'ru': 'Уткир Хашимов',
        'en': 'O‘tkir Hoshimov',
      },
      'description': {
        'uz': 'Insoniylik, hayot sinovlari, oila va jamiyat haqida o‘ylashga undaydigan roman.',
        'ru': 'Роман, заставляющий задуматься о человечности, жизненных испытаниях, семье и обществе.',
        'en': 'A novel that invites reflection on humanity, life challenges, family and society.',
      },
      'category': 'classic',
      'age': '14+',
      'icon': Icons.local_library_rounded,
      'color': const Color(0xFF475569),
    },
    {
      'id': 'ertaklar',
      'title': {
        'uz': 'O‘zbek xalq ertaklari',
        'ru': 'Узбекские народные сказки',
        'en': 'Uzbek Folk Tales',
      },
      'author': {
        'uz': 'Xalq og‘zaki ijodi',
        'ru': 'Устное народное творчество',
        'en': 'Traditional folklore',
      },
      'description': {
        'uz': 'Turli ertaklar orqali yaxshilik, do‘stlik, aql-zakovat va mehnatsevarlik haqida bilib ol.',
        'ru': 'Познакомься с добром, дружбой, мудростью и трудолюбием через народные сказки.',
        'en': 'Discover kindness, friendship, wisdom and hard work through traditional folk tales.',
      },
      'category': 'folklore',
      'age': '7+',
      'icon': Icons.child_care_rounded,
      'color': const Color(0xFF16A34A),
    },
  ];

  final List<Map<String, String>> _categories = [
    {'id': 'all', 'uz': 'Barchasi', 'ru': 'Все', 'en': 'All'},
    {
      'id': 'adventure',
      'uz': 'Sarguzasht',
      'ru': 'Приключения',
      'en': 'Adventure',
    },
    {'id': 'classic', 'uz': 'Klassika', 'ru': 'Классика', 'en': 'Classics'},
    {'id': 'folklore', 'uz': 'Ertaklar', 'ru': 'Сказки', 'en': 'Folk tales'},
  ];

  String _bookText(Map<String, dynamic> book, String field) {
    final values = book[field] as Map<String, String>;
    return values[_language] ?? values['uz']!;
  }

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _savedBooks.addAll(prefs.getStringList('readingSavedBooks') ?? []);
      _completedBooks.addAll(
        prefs.getStringList('readingCompletedBooks') ?? [],
      );
      _isLoading = false;
    });
  }

  Future<void> _toggleSaved(Map<String, dynamic> book) async {
    final prefs = await SharedPreferences.getInstance();
    final id = book['id'] as String;

    setState(() {
      if (_savedBooks.contains(id)) {
        _savedBooks.remove(id);
      } else {
        _savedBooks.add(id);
      }
    });

    await prefs.setStringList('readingSavedBooks', _savedBooks.toList());
  }

  Future<void> _toggleCompleted(Map<String, dynamic> book) async {
    final prefs = await SharedPreferences.getInstance();
    final id = book['id'] as String;

    setState(() {
      if (_completedBooks.contains(id)) {
        _completedBooks.remove(id);
      } else {
        _completedBooks.add(id);
        _savedBooks.remove(id);
      }
    });

    await prefs.setStringList(
      'readingCompletedBooks',
      _completedBooks.toList(),
    );

    await prefs.setStringList('readingSavedBooks', _savedBooks.toList());
  }

  List<Map<String, dynamic>> get _filteredBooks {
    final query = _searchController.text.toLowerCase().trim();

    final result = _books.where((book) {
      final matchesCategory =
          _selectedCategory == 'all' || book['category'] == _selectedCategory;

      final searchableText = [
        _bookText(book, 'title'),
        _bookText(book, 'author'),
        _bookText(book, 'description'),
        book['age'],
      ].join(' ').toLowerCase();

      final matchesSearch = query.isEmpty || searchableText.contains(query);

      final id = book['id'] as String;

      final matchesTab = switch (_selectedTab) {
        'saved' => _savedBooks.contains(id),
        'completed' => _completedBooks.contains(id),
        _ => true,
      };

      return matchesCategory && matchesSearch && matchesTab;
    }).toList();

    return result;
  }

  void _showBookDetails(Map<String, dynamic> book) {
    final color = book['color'] as Color;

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
            final saved = _savedBooks.contains(book['id']);
            final completed = _completedBooks.contains(book['id']);

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Center(
                      child: Container(
                        width: 110,
                        height: 145,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [color, color.withValues(alpha: 0.65)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.2),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          book['icon'] as IconData,
                          color: Colors.white,
                          size: 55,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      _bookText(book, 'title'),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _bookText(book, 'author'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      children: [
                        Chip(
                          avatar: const Icon(
                            Icons.person_outline_rounded,
                            size: 17,
                          ),
                          label: Text(
                            '${tr('Tavsiya etilgan yosh', 'Рекомендуемый возраст', 'Suggested age')}: ${book['age']}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _bookText(book, 'description'),
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(height: 1.6),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          await _toggleSaved(book);
                          refreshSheet(() {});
                        },
                        icon: Icon(
                          saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_add_outlined,
                        ),
                        label: Text(
                          saved
                              ? tr(
                                  'O‘qish ro‘yxatidan olish',
                                  'Убрать из списка чтения',
                                  'Remove from reading list',
                                )
                              : tr(
                                  'O‘qish ro‘yxatiga qo‘shish',
                                  'Добавить в список чтения',
                                  'Add to reading list',
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await _toggleCompleted(book);
                          refreshSheet(() {});
                        },
                        icon: Icon(
                          completed
                              ? Icons.check_circle_rounded
                              : Icons.check_circle_outline_rounded,
                        ),
                        label: Text(
                          completed
                              ? tr(
                                  'O‘qilgan deb belgilangan',
                                  'Отмечено как прочитанное',
                                  'Marked as read',
                                )
                              : tr(
                                  'O‘qib bo‘ldim',
                                  'Я прочитал(а)',
                                  'Mark as read',
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tr(
                        'Eslatma: bu katalog kitoblar haqida ma’lumot beradi. Kitoblarning to‘liq matni hozircha ilovaga kiritilmagan.',
                        'Примечание: каталог содержит информацию о книгах. Полные тексты пока не добавлены в приложение.',
                        'Note: this catalog provides information about books. Full book texts are not included yet.',
                      ),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBookCard(Map<String, dynamic> book) {
    final colors = Theme.of(context).colorScheme;
    final color = book['color'] as Color;
    final id = book['id'] as String;
    final saved = _savedBooks.contains(id);
    final completed = _completedBooks.contains(id);

    return Card(
      color: colors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showBookDetails(book),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 82,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.65)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  book['icon'] as IconData,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _bookText(book, 'title'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _bookText(book, 'author'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 7,
                      runSpacing: 5,
                      children: [
                        _buildSmallLabel('${book['age']}', colors.primary),
                        if (completed)
                          _buildSmallLabel(
                            tr('O‘qilgan', 'Прочитано', 'Read'),
                            const Color(0xFF16A34A),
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
                color: saved ? colors.primary : colors.onSurfaceVariant,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSmallLabel(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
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
    final books = _filteredBooks;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('Kitobxonlik', 'Чтение', 'Reading'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEA580C), Color(0xFFDB2777)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.menu_book_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tr(
                            'Kitoblar bilan yangi olamlarni kashf et!',
                            'Открывай новые миры с книгами!',
                            'Discover new worlds through books!',
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            'O‘qi, o‘rgan, tasavvur qil va bilimlaringni kengaytir.',
                            'Читай, учись, воображай и расширяй свои знания.',
                            'Read, learn, imagine and expand your knowledge.',
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            height: 1.5,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatistic(
                          tr('Kitoblar', 'Книги', 'Books'),
                          _books.length.toString(),
                          Icons.menu_book_rounded,
                          colors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatistic(
                          tr('O‘qish ro‘yxati', 'В списке', 'Saved'),
                          _savedBooks.length.toString(),
                          Icons.bookmark_rounded,
                          const Color(0xFFEA580C),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatistic(
                          tr('O‘qilgan', 'Прочитано', 'Read'),
                          _completedBooks.length.toString(),
                          Icons.check_circle_rounded,
                          const Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: tr(
                        'Kitob yoki muallifni qidirish...',
                        'Поиск книги или автора...',
                        'Search books or authors...',
                      ),
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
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
                  const SizedBox(height: 20),
                  Text(
                    tr('Kitoblar ro‘yxati', 'Каталог книг', 'Book catalog'),
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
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
                  const SizedBox(height: 18),
                  Text(
                    tr('Mening kitoblarim', 'Мои книги', 'My books'),
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildTabChip('all', tr('Barchasi', 'Все', 'All')),
                      _buildTabChip(
                        'saved',
                        tr(
                          'O‘qish ro‘yxatim',
                          'Хочу прочитать',
                          'Reading list',
                        ),
                      ),
                      _buildTabChip(
                        'completed',
                        tr('O‘qilgan', 'Прочитано', 'Read'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedTab == 'saved'
                              ? tr(
                                  'O‘qish uchun saqlangan kitoblar',
                                  'Книги в списке чтения',
                                  'Books saved to read',
                                )
                              : _selectedTab == 'completed'
                              ? tr(
                                  'O‘qib tugatilgan kitoblar',
                                  'Прочитанные книги',
                                  'Completed books',
                                )
                              : tr('Barcha kitoblar', 'Все книги', 'All books'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${books.length}',
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (books.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 38),
                      child: Column(
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            size: 48,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            tr(
                              'Bu ro‘yxatda hozircha kitob yo‘q.',
                              'В этом списке пока нет книг.',
                              'There are no books in this list yet.',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    )
                  else
                    ...books.map(_buildBookCard),
                ],
              ),
      ),
    );
  }

  Widget _buildStatistic(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant
              .withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(
              fontSize: 10,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabChip(String id, String title) {
    return ChoiceChip(
      label: Text(title),
      selected: _selectedTab == id,
      onSelected: (_) {
        setState(() {
          _selectedTab = id;
        });
      },
    );
  }
}
