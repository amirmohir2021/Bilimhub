
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_localizations.dart';
import '../widgets/section_header.dart';
import '../widgets/category_card.dart';
import '../widgets/course_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color primaryColor = Color(0xFF3468F5);

  String studentName = 'Azizbek';
  String searchQuery = '';

  final TextEditingController searchController =
  TextEditingController();

  Set<String> selectedCategories = {};
  Set<String> selectedTopics = {};
  String customInterest = '';

  bool isLoading = true;

  final List<_HomeCategory> categories = [
    _HomeCategory(
      titleKey: 'programming',
      title: 'Dasturlash va IT',
      icon: Icons.code_rounded,
      color: const Color(0xFF3468F5),
      keywords: ['python', 'flutter', 'dasturlash', 'it'],
    ),
    _HomeCategory(
      titleKey: 'mathematics',
      title: 'Matematika',
      icon: Icons.calculate_rounded,
      color: const Color(0xFF8B5CF6),
      keywords: ['matematika', 'algebra', 'geometriya', 'mantiq'],
    ),
    _HomeCategory(
      titleKey: 'nature',
      title: 'Tabiat va fan',
      icon: Icons.eco_rounded,
      color: const Color(0xFF16A36A),
      keywords: ['tabiat', 'biologiya', 'fizika', 'kimyo'],
    ),
    _HomeCategory(
      titleKey: 'art',
      title: 'San’at va dizayn',
      icon: Icons.palette_rounded,
      color: const Color(0xFFEC8B35),
      keywords: ['san’at', 'dizayn', 'rasm', 'ijod'],
    ),
    _HomeCategory(
      titleKey: 'robotics',
      title: 'Robototexnika',
      icon: Icons.smart_toy_rounded,
      color: const Color(0xFF0D9BB5),
      keywords: ['robot', 'robototexnika', 'muhandislik'],
    ),
    _HomeCategory(
      titleKey: 'books',
      title: 'Kitoblar',
      icon: Icons.menu_book_rounded,
      color: const Color(0xFFE05C87),
      keywords: ['kitob', 'adabiyot', 'o‘qish', 'til'],
    ),
  ];

  final List<_HomeCourse> courses = [
    _HomeCourse(
      titleKey: 'programming_basics',
      descriptionKey: 'beginner_level',
      title: 'Dasturlash asoslari',
      description: 'Boshlang‘ich daraja',
      icon: Icons.code_rounded,
      category: 'Dasturlash va IT',
      keywords: ['python', 'flutter', 'dasturlash', 'it'],
      details:
      'Dasturlashning asosiy tushunchalarini o‘rganing. '
          'Oddiy kodlar, o‘zgaruvchilar va amaliy mashqlar '
          'orqali dasturlash olamiga ilk qadam qo‘ying.',
    ),
    _HomeCourse(
      titleKey: 'math_world',
      descriptionKey: 'interesting_problems',
      title: 'Matematika olami',
      description: 'Qiziqarli masalalar',
      icon: Icons.calculate_rounded,
      category: 'Matematika va mantiq',
      keywords: ['matematika', 'algebra', 'mantiq', 'geometriya'],
      details:
      'Matematik fikrlashni rivojlantiring. '
          'Qiziqarli masalalar va mantiqiy topshiriqlar '
          'orqali bilimlaringizni mustahkamlang.',
    ),
    _HomeCourse(
      titleKey: '',
      descriptionKey: '',
      title: 'Robototexnikaga kirish',
      description: 'Ijodiy va amaliy mashg‘ulotlar',
      icon: Icons.smart_toy_rounded,
      category: 'Muhandislik va texnika',
      keywords: ['robot', 'robototexnika', 'elektronika'],
      details:
      'Robotlar qanday ishlashini o‘rganing. '
          'Muhandislik fikrlashi va texnik ijodkorlikni '
          'rivojlantiring.',
    ),
    _HomeCourse(
      titleKey: '',
      descriptionKey: '',
      title: 'Ijodiy dizayn',
      description: 'Dizayn asoslari',
      icon: Icons.palette_rounded,
      category: 'San’at va dizayn',
      keywords: ['dizayn', 'rasm', 'ui/ux', 'ijod'],
      details:
      'Ranglar, shakllar va kompozitsiya bilan ishlashni '
          'o‘rganing. O‘z ijodiy g‘oyalaringizni namoyish eting.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      studentName = (prefs.getString('name') ?? 'Azizbek').trim();

      if (studentName.isEmpty) {
        studentName = 'Azizbek';
      }

      selectedCategories =
          (prefs.getStringList('interestCategories') ?? []).toSet();

      selectedTopics =
          (prefs.getStringList('interestTopics') ?? []).toSet();

      customInterest = prefs.getString('customInterest') ?? '';

      isLoading = false;
    });
  }

  String localizedCategory(_HomeCategory category) {
    return AppLocalizations.text(category.titleKey);
  }

  String localizedCourseTitle(_HomeCourse course) {
    if (course.titleKey.isEmpty) return course.title;
    return AppLocalizations.text(course.titleKey);
  }

  String localizedCourseDescription(_HomeCourse course) {
    if (course.descriptionKey.isEmpty) return course.description;
    return AppLocalizations.text(course.descriptionKey);
  }

  bool matchesSearch(String value) {
    return value.toLowerCase().contains(searchQuery.toLowerCase());
  }

  List<_HomeCategory> get visibleCategories {
    if (searchQuery.trim().isEmpty) return categories;

    return categories.where((category) {
      return matchesSearch(category.title) ||
          matchesSearch(localizedCategory(category)) ||
          category.keywords.any(matchesSearch);
    }).toList();
  }

  int recommendationScore(_HomeCourse course) {
    int score = 0;

    for (final topic in selectedTopics) {
      final value = topic.toLowerCase();

      if (course.keywords.any((keyword) =>
      value.contains(keyword) || keyword.contains(value))) {
        score += 3;
      }
    }

    for (final category in selectedCategories) {
      if (category == course.category) {
        score += 2;
      }

      if (course.keywords.any((keyword) =>
          category.toLowerCase().contains(keyword))) {
        score += 1;
      }
    }

    final custom = customInterest.toLowerCase();

    if (custom.isNotEmpty &&
        course.keywords.any((keyword) => custom.contains(keyword))) {
      score += 2;
    }

    return score;
  }

  List<_HomeCourse> get visibleCourses {
    final result = courses.where((course) {
      if (searchQuery.trim().isEmpty) return true;

      return matchesSearch(course.title) ||
          matchesSearch(localizedCourseTitle(course)) ||
          matchesSearch(course.description) ||
          matchesSearch(localizedCourseDescription(course)) ||
          matchesSearch(course.category) ||
          course.keywords.any(matchesSearch);
    }).toList();

    result.sort((a, b) =>
        recommendationScore(b).compareTo(recommendationScore(a)));

    return result;
  }

  void openCategory(_HomeCategory category) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: const BoxDecoration(
            color: Color(0xFFF6F8FC),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 20),
                Row(
                  children: [
                    Icon(category.icon, color: category.color, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        localizedCategory(category),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Bu yo‘nalish bo‘yicha qiziqarli bilimlar va '
                      'mashg‘ulotlar tez orada shu yerda jamlanadi.',
                  style: TextStyle(fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Sizga mos kurslar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ...courses
                    .where((course) =>
                course.category == category.title ||
                    course.keywords.any((keyword) =>
                        category.keywords.contains(keyword)))
                    .map(
                      (course) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(course.icon, color: primaryColor),
                    title: Text(localizedCourseTitle(course)),
                    subtitle: Text(
                      localizedCourseDescription(course),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      openCourse(course);
                    },
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  void openCourse(_HomeCourse course) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: Icon(
            course.icon,
            color: primaryColor,
            size: 42,
          ),
          title: Text(
            localizedCourseTitle(course),
            textAlign: TextAlign.center,
          ),
          content: Text(
            course.details,
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Yopish'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Bu kurs hozircha demo rejimda. '
                          'Darslar keyingi bosqichda qo‘shiladi.',
                    ),
                  ),
                );
              },
              child: const Text('Kursni ko‘rish'),
            ),
          ],
        );
      },
    );
  }

  void openNotifications() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      builder: (context) {
        return const SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 12, 24, 35),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  size: 48,
                  color: primaryColor,
                ),
                SizedBox(height: 12),
                Text(
                  'Bildirishnomalar',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Hozircha yangi bildirishnomalar yo‘q.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final displayedCategories = visibleCategories;
    final displayedCourses = visibleCourses;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      Icons.school_rounded,
                      color: colors.primary,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'BilimHub',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: openNotifications,
                    icon: const Icon(Icons.notifications_none_rounded),
                    tooltip: 'Bildirishnomalar',
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Text(
                '${AppLocalizations.text('hello')} $studentName',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                AppLocalizations.text('learn_today'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.trim();
                  });
                },
                decoration: InputDecoration(
                  hintText: AppLocalizations.text('search_hint'),
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                    onPressed: () {
                      searchController.clear();
                      setState(() {
                        searchQuery = '';
                      });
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
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),

              const SizedBox(height: 24),

              if (searchQuery.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF3468F5),
                        Color(0xFF638BFA),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.text('learning_time'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.text('learning_banner'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 28),

              SectionHeader(
                title: AppLocalizations.text('directions'),
                subtitle: AppLocalizations.text('choose_direction'),
              ),

              const SizedBox(height: 14),

              if (displayedCategories.isEmpty)
                const _EmptySearchResult()
              else
                GridView.builder(
                  itemCount: displayedCategories.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (context, index) {
                    final category = displayedCategories[index];

                    return CategoryCard(
                      title: localizedCategory(category),
                      icon: category.icon,
                      color: category.color,
                      onTap: () => openCategory(category),
                    );
                  },
                ),

              const SizedBox(height: 28),

              SectionHeader(
                title: AppLocalizations.text('recommended_courses'),
                subtitle: selectedTopics.isNotEmpty ||
                    selectedCategories.isNotEmpty
                    ? 'Qiziqishlaringiz asosida tavsiyalar'
                    : AppLocalizations.text('interesting_for_you'),
              ),

              const SizedBox(height: 14),

              if (displayedCourses.isEmpty)
                const _EmptySearchResult()
              else
                SizedBox(
                  height: 190,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: displayedCourses.length,
                    separatorBuilder: (_, _) =>
                    const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final course = displayedCourses[index];

                      return SizedBox(
                        width: 245,
                        child: CourseCard(
                          title: localizedCourseTitle(course),
                          description: localizedCourseDescription(course),
                          icon: course.icon,
                          onTap: () => openCourse(course),
                        ),
                      );
                    },
                  ),
                ),

              if (searchQuery.isNotEmpty &&
                  displayedCategories.isEmpty &&
                  displayedCourses.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Text(
                    'Bu so‘rov bo‘yicha hech narsa topilmadi.',
                    textAlign: TextAlign.center,
                  ),
                ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeCategory {
  final String titleKey;
  final String title;
  final IconData icon;
  final Color color;
  final List<String> keywords;

  const _HomeCategory({
    required this.titleKey,
    required this.title,
    required this.icon,
    required this.color,
    required this.keywords,
  });
}

class _HomeCourse {
  final String titleKey;
  final String descriptionKey;
  final String title;
  final String description;
  final IconData icon;
  final String category;
  final List<String> keywords;
  final String details;

  const _HomeCourse({
    required this.titleKey,
    required this.descriptionKey,
    required this.title,
    required this.description,
    required this.icon,
    required this.category,
    required this.keywords,
    required this.details,
  });
}

class _EmptySearchResult extends StatelessWidget {
  const _EmptySearchResult();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 22),
      child: Center(
        child: Text(
          'Mos natija topilmadi.',
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
