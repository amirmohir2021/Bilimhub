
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
  String studentName = 'Azizbek';

  @override
  void initState() {
    super.initState();
    loadStudentName();
  }

  Future<void> loadStudentName() async {
    final prefs = await SharedPreferences.getInstance();

    final name = prefs.getString('name') ?? 'Azizbek';

    if (!mounted) return;

    setState(() {
      studentName = name.trim().isEmpty ? 'Azizbek' : name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Yuqori qism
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
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none_rounded),
                    tooltip: 'Notifications',
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Shaxsiy salomlashuv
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

              // Qidiruv
              TextField(
                decoration: InputDecoration(
                  hintText: AppLocalizations.text('search_hint'),
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: colors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // O'rganishga undovchi banner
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

              // Yo'nalishlar
              SectionHeader(
                title: AppLocalizations.text('directions'),
                subtitle: AppLocalizations.text('choose_direction'),
              ),

              const SizedBox(height: 14),

              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.92,
                children: [
                  CategoryCard(
                    title: AppLocalizations.text('programming'),
                    icon: Icons.code_rounded,
                    color: const Color(0xFF3468F5),
                  ),
                  CategoryCard(
                    title: AppLocalizations.text('mathematics'),
                    icon: Icons.calculate_rounded,
                    color: const Color(0xFF8B5CF6),
                  ),
                  CategoryCard(
                    title: AppLocalizations.text('nature'),
                    icon: Icons.eco_rounded,
                    color: const Color(0xFF16A36A),
                  ),
                  CategoryCard(
                    title: AppLocalizations.text('art'),
                    icon: Icons.palette_rounded,
                    color: const Color(0xFFEC8B35),
                  ),
                  CategoryCard(
                    title: AppLocalizations.text('robotics'),
                    icon: Icons.smart_toy_rounded,
                    color: const Color(0xFF0D9BB5),
                  ),
                  CategoryCard(
                    title: AppLocalizations.text('books'),
                    icon: Icons.menu_book_rounded,
                    color: const Color(0xFFE05C87),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Tavsiya etilgan kurslar
              SectionHeader(
                title: AppLocalizations.text('recommended_courses'),
                subtitle: AppLocalizations.text('interesting_for_you'),
              ),

              const SizedBox(height: 14),

              SizedBox(
                height: 190,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    SizedBox(
                      width: 245,
                      child: CourseCard(
                        title: AppLocalizations.text('programming_basics'),
                        description:
                        AppLocalizations.text('beginner_level'),
                        icon: Icons.code_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 245,
                      child: CourseCard(
                        title: AppLocalizations.text('math_world'),
                        description:
                        AppLocalizations.text('interesting_problems'),
                        icon: Icons.calculate_rounded,
                      ),
                    ),
                  ],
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
