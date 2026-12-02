
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_localizations.dart';

class DiscoveryProjectsPage extends StatefulWidget {
  const DiscoveryProjectsPage({super.key});

  @override
  State<DiscoveryProjectsPage> createState() =>
      _DiscoveryProjectsPageState();
}

class _DiscoveryProjectsPageState
    extends State<DiscoveryProjectsPage> {
  final TextEditingController _searchController =
  TextEditingController();

  final Set<String> _completedProjects = {};

  String _selectedCategory = 'all';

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

  final List<Map<String, dynamic>> _projects = [
    {
      'id': 'water',
      'category': 'science',
      'icon': Icons.science_rounded,
      'color': Color(0xFF16A34A),
      'title': {
        'uz': 'Suvning sirli sayohati',
        'ru': 'Тайное путешествие воды',
        'en': 'The secret journey of water',
      },
      'description': {
        'uz': 'Suvning bug‘lanishi va tomchilarga aylanishini kuzat.',
        'ru': 'Наблюдай за испарением воды и образованием капель.',
        'en': 'Observe water evaporation and condensation.',
      },
      'age': '6–12',
      'level': {
        'uz': 'Oson',
        'ru': 'Легко',
        'en': 'Easy',
      },
      'materials': {
        'uz': 'Shaffof stakan, suv, likopcha.',
        'ru': 'Прозрачный стакан, вода, тарелка.',
        'en': 'Clear glass, water, plate.',
      },
      'steps': [
        {
          'uz': 'Stakanga ozroq suv quy.',
          'ru': 'Налей немного воды в стакан.',
          'en': 'Pour some water into a glass.',
        },
        {
          'uz': 'Stakanni likopcha bilan yop.',
          'ru': 'Накрой стакан тарелкой.',
          'en': 'Cover the glass with a plate.',
        },
        {
          'uz': 'Katta yoshli kishi bilan kuzatish olib bor.',
          'ru': 'Наблюдай вместе со взрослым.',
          'en': 'Observe the process with an adult.',
        },
      ],
    },
    {
      'id': 'python',
      'category': 'programming',
      'icon': Icons.code_rounded,
      'color': Color(0xFF3468F5),
      'title': {
        'uz': 'Birinchi Python dasturim',
        'ru': 'Моя первая программа на Python',
        'en': 'My first Python program',
      },
      'description': {
        'uz': 'Python yordamida ekranga xabar chiqarishni o‘rgan.',
        'ru': 'Научись выводить сообщение с помощью Python.',
        'en': 'Learn to display a message using Python.',
      },
      'age': '10–16',
      'level': {
        'uz': 'Boshlang‘ich',
        'ru': 'Начальный',
        'en': 'Beginner',
      },
      'materials': {
        'uz': 'Kompyuter va Python muhiti.',
        'ru': 'Компьютер и среда Python.',
        'en': 'Computer and Python environment.',
      },
      'steps': [
        {
          'uz': 'Python dasturini och.',
          'ru': 'Открой Python.',
          'en': 'Open Python.',
        },
        {
          'uz': 'print("Salom, BilimHub!") kodini yoz.',
          'ru': 'Напиши print("Привет, BilimHub!").',
          'en': 'Write print("Hello, BilimHub!").',
        },
        {
          'uz': 'Dasturni ishga tushir va natijani kuzat.',
          'ru': 'Запусти программу и посмотри результат.',
          'en': 'Run the program and observe the result.',
        },
      ],
    },
    {
      'id': 'drawing',
      'category': 'creative',
      'icon': Icons.palette_rounded,
      'color': Color(0xFFEC4899),
      'title': {
        'uz': 'Mening ijodiy posterim',
        'ru': 'Мой творческий постер',
        'en': 'My creative poster',
      },
      'description': {
        'uz': 'O‘zing yoqtirgan mavzuda rangli poster yarat.',
        'ru': 'Создай яркий постер на любимую тему.',
        'en': 'Create a colorful poster about a topic you like.',
      },
      'age': '6–16',
      'level': {
        'uz': 'Oson',
        'ru': 'Легко',
        'en': 'Easy',
      },
      'materials': {
        'uz': 'Qog‘oz, qalamlar yoki dizayn dasturi.',
        'ru': 'Бумага, карандаши или программа для дизайна.',
        'en': 'Paper, pencils or a design app.',
      },
      'steps': [
        {
          'uz': 'Poster mavzusini tanla.',
          'ru': 'Выбери тему постера.',
          'en': 'Choose a poster topic.',
        },
        {
          'uz': 'Ranglar va rasmlarni rejalashtir.',
          'ru': 'Продумай цвета и изображения.',
          'en': 'Plan the colors and images.',
        },
        {
          'uz': 'Poster yarat va unga nom ber.',
          'ru': 'Создай постер и дай ему название.',
          'en': 'Create the poster and give it a title.',
        },
      ],
    },
    {
      'id': 'bridge',
      'category': 'engineering',
      'icon': Icons.architecture_rounded,
      'color': Color(0xFF8B5CF6),
      'title': {
        'uz': 'Qog‘ozdan mustahkam ko‘prik',
        'ru': 'Прочный мост из бумаги',
        'en': 'A strong paper bridge',
      },
      'description': {
        'uz': 'Qog‘oz shakli mustahkamlikka qanday ta’sir qilishini o‘rgan.',
        'ru': 'Узнай, как форма бумаги влияет на прочность.',
        'en': 'Explore how paper shape affects strength.',
      },
      'age': '8–14',
      'level': {
        'uz': 'O‘rta',
        'ru': 'Средний',
        'en': 'Medium',
      },
      'materials': {
        'uz': 'Qog‘oz, ikkita kitob va kichik tanga.',
        'ru': 'Бумага, две книги и небольшая монета.',
        'en': 'Paper, two books and a small coin.',
      },
      'steps': [
        {
          'uz': 'Ikki kitob orasida kichik masofa qoldir.',
          'ru': 'Оставь небольшое расстояние между книгами.',
          'en': 'Leave a small gap between two books.',
        },
        {
          'uz': 'Qog‘ozni buklab, ko‘prik shaklini yarat.',
          'ru': 'Сложи бумагу в форме моста.',
          'en': 'Fold the paper into a bridge shape.',
        },
        {
          'uz': 'Kattalar nazoratida tangani qo‘yib sinab ko‘r.',
          'ru': 'Проверь мост с монетой под присмотром взрослого.',
          'en': 'Test it with a coin under adult supervision.',
        },
      ],
    },
  ];

  String _value(Map<String, String> values) {
    return values[_language] ?? values['uz']!;
  }

  @override
  void initState() {
    super.initState();
    _loadCompletedProjects();
  }

  Future<void> _loadCompletedProjects() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _completedProjects.addAll(
        prefs.getStringList('completedDiscoveryProjects') ?? [],
      );
    });
  }

  Future<void> _toggleCompleted(String id) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      if (_completedProjects.contains(id)) {
        _completedProjects.remove(id);
      } else {
        _completedProjects.add(id);
      }
    });

    await prefs.setStringList(
      'completedDiscoveryProjects',
      _completedProjects.toList(),
    );
  }

  List<Map<String, dynamic>> get _filteredProjects {
    final query = _searchController.text.toLowerCase().trim();

    return _projects.where((project) {
      final matchesCategory = _selectedCategory == 'all' ||
          project['category'] == _selectedCategory;

      final title = _value(
        project['title'] as Map<String, String>,
      ).toLowerCase();

      final description = _value(
        project['description'] as Map<String, String>,
      ).toLowerCase();

      final matchesSearch =
          query.isEmpty ||
              title.contains(query) ||
              description.contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _showProject(Map<String, dynamic> project) {
    final color = project['color'] as Color;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, refreshSheet) {
            final isCompleted =
            _completedProjects.contains(project['id']);

            final steps = project['steps'] as List;

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
                child: Column(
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
                    const SizedBox(height: 24),
                    Icon(
                      project['icon'] as IconData,
                      size: 42,
                      color: color,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _value(project['title'] as Map<String, String>),
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _value(
                        project['description'] as Map<String, String>,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _infoRow(
                      Icons.person_outline,
                      tr('Yosh', 'Возраст', 'Age'),
                      '${project['age']}',
                    ),
                    _infoRow(
                      Icons.signal_cellular_alt_rounded,
                      tr('Daraja', 'Уровень', 'Level'),
                      _value(project['level'] as Map<String, String>),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      tr('Kerakli materiallar', 'Материалы', 'Materials'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      _value(
                        project['materials'] as Map<String, String>,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      tr('Bajarish bosqichlari', 'Этапы выполнения', 'Steps'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(steps.length, (index) {
                      final step = steps[index] as Map<String, String>;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: color.withValues(alpha: 0.12),
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(_value(step))),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        tr(
                          'Xavfsizlik: tajribalarni ota-ona yoki katta yoshli kishi nazoratida bajar.',
                          'Безопасность: выполняй эксперименты под присмотром взрослого.',
                          'Safety: do experiments with adult supervision.',
                        ),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          await _toggleCompleted(project['id'] as String);
                          refreshSheet(() {});
                        },
                        icon: Icon(
                          isCompleted
                              ? Icons.check_circle
                              : Icons.task_alt,
                        ),
                        label: Text(
                          isCompleted
                              ? tr('Bajarildi', 'Выполнено', 'Completed')
                              : tr(
                            'Bajarildi deb belgilash',
                            'Отметить выполненным',
                            'Mark as completed',
                          ),
                        ),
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

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 19, color: Colors.grey),
          const SizedBox(width: 9),
          Text('$label: '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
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
    final projects = _filteredProjects;

    final categories = [
      {
        'id': 'all',
        'label': tr('Barchasi', 'Все', 'All'),
      },
      {
        'id': 'science',
        'label': tr('Tajriba', 'Эксперименты', 'Experiments'),
      },
      {
        'id': 'programming',
        'label': tr('Dasturlash', 'Программирование', 'Programming'),
      },
      {
        'id': 'creative',
        'label': tr('Ijod', 'Творчество', 'Creative'),
      },
      {
        'id': 'engineering',
        'label': tr('Muhandislik', 'Инженерия', 'Engineering'),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('Tajriba va loyihalar', 'Эксперименты и проекты', 'Experiments & Projects'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF3468F5),
                    Color(0xFF7048E8),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr(
                      'G‘oyangni haqiqiy loyihaga aylantir!',
                      'Преврати идею в настоящий проект!',
                      'Turn your idea into a real project!',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'O‘rgan, tajriba qil va o‘z ijodingni namoyon et.',
                      'Учись, экспериментируй и проявляй творчество.',
                      'Learn, experiment and show your creativity.',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: tr(
                  'Loyiha qidirish...',
                  'Поиск проектов...',
                  'Search projects...',
                ),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final id = category['id']!;

                  return ChoiceChip(
                    label: Text(category['label']!),
                    selected: _selectedCategory == id,
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = id;
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr('Loyihalar', 'Проекты', 'Projects'),
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '${projects.length}',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (projects.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Text(
                    tr(
                      'Loyiha topilmadi',
                      'Проекты не найдены',
                      'No projects found',
                    ),
                  ),
                ),
              )
            else
              ...projects.map((project) {
                final color = project['color'] as Color;
                final completed =
                _completedProjects.contains(project['id']);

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
                    onTap: () => _showProject(project),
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
                              project['icon'] as IconData,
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
                                  _value(
                                    project['title'] as Map<String, String>,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  _value(
                                    project['description']
                                    as Map<String, String>,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  '${tr('Yosh', 'Возраст', 'Age')}: ${project['age']}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: colors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            completed
                                ? Icons.check_circle_rounded
                                : Icons.arrow_forward_ios_rounded,
                            color: completed
                                ? Colors.green
                                : colors.onSurfaceVariant,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            const SizedBox(height: 18),
            Text(
              tr(
                'Bajarilgan loyihalar: ${_completedProjects.length}',
                'Выполнено проектов: ${_completedProjects.length}',
                'Completed projects: ${_completedProjects.length}',
              ),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
