
import 'package:flutter/material.dart';

class SkillsProfilePage extends StatelessWidget {
  const SkillsProfilePage({super.key});

  static const Color primaryColor = Color(0xFF3468F5);

  static const List<Map<String, dynamic>> sections = [
    {
      'icon': Icons.computer_rounded,
      'title': 'Texnik ko‘nikmalar',
      'subtitle': 'IT, dasturlash, matematika va boshqa bilimlar',
      'details': 'Dasturlash, dizayn, texnologiya, matematika va boshqa texnik yo‘nalishlardagi ko‘nikmalaringiz shu yerda shakllanadi.',
    },
    {
      'icon': Icons.build_rounded,
      'title': 'Amaliy ko‘nikmalar',
      'subtitle': 'Loyiha va topshiriqlar orqali egallangan qobiliyatlar',
      'details': 'Bajarilgan topshiriqlar, amaliy mashg‘ulotlar va loyihalar asosida rivojlangan ko‘nikmalar qayd etiladi.',
    },
    {
      'icon': Icons.groups_rounded,
      'title': 'Yumshoq ko‘nikmalar',
      'subtitle': 'Muloqot, jamoa, mas’uliyat va yetakchilik',
      'details': 'Muloqot, hamkorlik, sabr, mas’uliyat, muammolarni hal qilish va yetakchilik kabi ko‘nikmalar baholanadi.',
    },
    {
      'icon': Icons.trending_up_rounded,
      'title': 'Rivojlanayotgan ko‘nikmalar',
      'subtitle': 'Hozir o‘rganayotgan va mashq qilayotgan qobiliyatlar',
      'details': 'Hozir o‘rganayotgan ko‘nikmalaringiz va ular ustida bajarilgan mashqlar ko‘rsatiladi.',
    },
    {
      'icon': Icons.verified_rounded,
      'title': 'Tasdiqlangan ko‘nikmalar',
      'subtitle': 'Mentor, o‘qituvchi va markaz tasdiqlagan natijalar',
      'details': 'Ko‘nikmaning kim tomonidan, qachon va qanday baholash asosida tasdiqlangani ko‘rsatiladi.',
    },
    {
      'icon': Icons.analytics_rounded,
      'title': 'Ko‘nikmalar rivojlanishi',
      'subtitle': 'Vaqt davomida erishilgan o‘sish',
      'details': 'Ko‘nikmalaringizning rivojlanish tarixi, baholashlar va amaliy natijalar asosida shakllanadi.',
    },
  ];

  void openSection(BuildContext context, Map<String, dynamic> section) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _SkillDetailPage(section: section),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        title: const Text(
          'Ko‘nikmalarim',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF6F8FC),
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.psychology_rounded,
                  size: 42,
                  color: primaryColor,
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mening ko‘nikmalarim',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Bilim va tajribam asosida shakllanadigan qobiliyatlarim.',
                        style: TextStyle(
                          color: Colors.grey,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Ko‘nikma yo‘nalishlari',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...sections.map(
                (section) => _SkillMenuItem(
              icon: section['icon'] as IconData,
              title: section['title'] as String,
              subtitle: section['subtitle'] as String,
              onTap: () => openSection(context, section),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0FF),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: primaryColor,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Qiziqish bildirgan mavzu avtomatik ravishda egallangan ko‘nikma hisoblanmaydi. Ko‘nikmalar amaliy ishlar va baholashlar asosida shakllanadi.',
                    style: TextStyle(height: 1.4),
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

class _SkillMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SkillMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 7,
          ),
          leading: Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF3468F5)),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(subtitle),
          trailing: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: Colors.grey,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _SkillDetailPage extends StatelessWidget {
  final Map<String, dynamic> section;

  const _SkillDetailPage({required this.section});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        title: Text(
          section['title'] as String,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF6F8FC),
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Icon(
                  section['icon'] as IconData,
                  size: 52,
                  color: const Color(0xFF3468F5),
                ),
                const SizedBox(height: 14),
                Text(
                  section['title'] as String,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  section['details'] as String,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.hourglass_empty_rounded,
                  size: 32,
                  color: Colors.grey,
                ),
                SizedBox(height: 10),
                Text(
                  'Hozircha ma’lumot yo‘q',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 5),
                Text(
                  'Ko‘nikmalaringiz o‘quv faoliyati, loyihalar va tasdiqlangan baholashlar orqali shakllanadi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    height: 1.4,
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
