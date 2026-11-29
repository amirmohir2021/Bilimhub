
import 'package:flutter/material.dart';

class MentorsProfilePage extends StatelessWidget {
  const MentorsProfilePage({super.key});

  static const Color primaryColor = Color(0xFF3468F5);
  static const Color backgroundColor = Color(0xFFF6F8FC);

  final List<Map<String, dynamic>> sections = const [
    {
      'title': 'Mening mentorlarim',
      'description': 'Menga biriktirilgan mentorlar',
      'icon': Icons.people_outline,
    },
    {
      'title': 'Mentor profili',
      'description': 'Mentorlarning tajribasi va mutaxassisligi',
      'icon': Icons.person_search_outlined,
    },
    {
      'title': 'Mentor baholari',
      'description': 'Bilim va ko‘nikmalar bo‘yicha baholashlar',
      'icon': Icons.star_outline_rounded,
    },
    {
      'title': 'Tavsiyanomalar',
      'description': 'Mentorlar tomonidan berilgan tavsiyalar',
      'icon': Icons.recommend_outlined,
    },
    {
      'title': 'Rivojlanish bo‘yicha fikrlar',
      'description': 'Kuchli tomonlar va rivojlanish yo‘nalishlari',
      'icon': Icons.trending_up_rounded,
    },
    {
      'title': 'Mentor bilan mashg‘ulotlar',
      'description': 'Uchrashuvlar va mashg‘ulotlar tarixi',
      'icon': Icons.event_note_outlined,
    },
    {
      'title': 'Tasdiqlangan natijalar',
      'description': 'Mentor tasdiqlagan loyiha va ko‘nikmalar',
      'icon': Icons.verified_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Mentorlarim va tavsiyalar',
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
                  Icons.workspace_premium_outlined,
                  color: Colors.white,
                  size: 34,
                ),
                SizedBox(height: 12),
                Text(
                  'Tajribali ustozlar bilan rivojlaning!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Mentorlarning tavsiyalari, baholari va '
                      'rivojlanishingiz bo‘yicha fikrlari shu yerda jamlanadi.',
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
            'Mentorlik bo‘limlari',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...sections.map((section) {
            return _MentorSectionCard(
              title: section['title'] as String,
              description: section['description'] as String,
              icon: section['icon'] as IconData,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MentorDetailPage(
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
                    'Faqat BilimHub tomonidan tekshirilgan '
                        'mentorlarning rasmiy baholari va tasdiqlari '
                        'ishonchli natija sifatida ko‘rsatiladi.',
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

class _MentorSectionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const _MentorSectionCard({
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
            color: MentorsProfilePage.primaryColor,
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

class MentorDetailPage extends StatelessWidget {
  final String title;
  final String description;

  const MentorDetailPage({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MentorsProfilePage.backgroundColor,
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
                  Icons.school_outlined,
                  size: 38,
                  color: MentorsProfilePage.primaryColor,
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
                'Hozircha ma’lumot mavjud emas.',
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
