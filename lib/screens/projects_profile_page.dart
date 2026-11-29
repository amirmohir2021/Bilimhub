
import 'package:flutter/material.dart';

class ProjectsProfilePage extends StatelessWidget {
  const ProjectsProfilePage({super.key});

  static const Color primaryColor = Color(0xFF3468F5);
  static const Color backgroundColor = Color(0xFFF6F8FC);

  final List<Map<String, dynamic>> sections = const [
    {
      'title': 'Barcha loyihalarim',
      'description': 'Barcha yaratgan loyihalaringiz',
      'icon': Icons.folder_copy_outlined,
    },
    {
      'title': 'Jarayondagi loyihalar',
      'description': 'Hozir ustida ishlayotgan loyihalar',
      'icon': Icons.pending_actions_outlined,
    },
    {
      'title': 'Yakunlangan loyihalar',
      'description': 'Tugallangan va topshirilgan ishlar',
      'icon': Icons.task_alt,
    },
    {
      'title': 'Jamoaviy loyihalar',
      'description': 'Boshqalar bilan birgalikda bajargan ishlar',
      'icon': Icons.groups_outlined,
    },
    {
      'title': 'Shaxsiy loyihalar',
      'description': 'Mustaqil ravishda yaratgan ishlaringiz',
      'icon': Icons.person_outline,
    },
    {
      'title': 'Loyiha fayllari va havolalar',
      'description': 'Kodlar, hujjatlar, rasmlar va loyiha manzillari',
      'icon': Icons.attach_file,
    },
    {
      'title': 'Mentor fikri va baholash',
      'description': 'Mentorlarning izohlari va tavsiyalari',
      'icon': Icons.rate_review_outlined,
    },
    {
      'title': 'Portfolio ko‘rinishi',
      'description': 'Loyihalaringizni yagona portfolio shaklida ko‘rish',
      'icon': Icons.workspace_premium_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Loyihalarim',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.rocket_launch_outlined,
                  color: Colors.white,
                  size: 32,
                ),
                SizedBox(height: 12),
                Text(
                  'G‘oyalaringizni loyihaga aylantiring!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Yaratgan ishlaringiz, tajribangiz va erishgan '
                      'natijalaringiz shu yerda jamlanadi.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Loyiha bo‘limlari',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...sections.map((section) {
            return _ProjectSectionCard(
              title: section['title'] as String,
              description: section['description'] as String,
              icon: section['icon'] as IconData,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProjectDetailPage(
                      title: section['title'] as String,
                      description: section['description'] as String,
                    ),
                  ),
                );
              },
            );
          }),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5EAF3)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: primaryColor,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Har bir loyiha manbasi alohida ko‘rsatiladi: '
                        'shaxsiy loyiha, kurs topshirig‘i yoki mentor '
                        'tomonidan tasdiqlangan loyiha.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectSectionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const _ProjectSectionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE9EDF5)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 7,
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF0FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: ProjectsProfilePage.primaryColor,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            description,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}

class ProjectDetailPage extends StatelessWidget {
  final String title;
  final String description;

  const ProjectDetailPage({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProjectsProfilePage.backgroundColor,
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0FF),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.folder_open_outlined,
                  size: 38,
                  color: ProjectsProfilePage.primaryColor,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Hozircha loyihalar mavjud emas.',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
