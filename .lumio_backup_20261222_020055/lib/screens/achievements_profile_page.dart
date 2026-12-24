
import 'package:flutter/material.dart';

class AchievementsProfilePage extends StatelessWidget {
  const AchievementsProfilePage({super.key});

  static const Color primaryColor = Color(0xFF3468F5);

  static const List<Map<String, dynamic>> sections = [
    {
      'icon': Icons.workspace_premium_rounded,
      'title': 'Sertifikatlar',
      'subtitle': 'Kurslar va ta’lim dasturlari sertifikatlari',
      'details': 'Tugatgan kurslaringiz va ta’lim dasturlari uchun berilgan sertifikatlar shu yerda saqlanadi.',
    },
    {
      'icon': Icons.school_rounded,
      'title': 'Diplomlar',
      'subtitle': 'Diplom va malaka hujjatlari',
      'details': 'Ta’lim muassasalari tomonidan berilgan diplomlar va malaka hujjatlari qayd etiladi.',
    },
    {
      'icon': Icons.military_tech_rounded,
      'title': 'Olimpiada natijalari',
      'subtitle': 'Fan olimpiadalari va tanlovlardagi natijalar',
      'details': 'Fan olimpiadalari, ilmiy tanlovlar, bosqichlar va egallangan o‘rinlar ko‘rsatiladi.',
    },
    {
      'icon': Icons.emoji_events_rounded,
      'title': 'Musobaqalar',
      'subtitle': 'Bilim bellashuvlari va boshqa musobaqalar',
      'details': 'BilimHub va boshqa tashkilotchilar o‘tkazgan musobaqalardagi ishtirok va natijalar qayd etiladi.',
    },
    {
      'icon': Icons.lightbulb_rounded,
      'title': 'Loyihalar yutuqlari',
      'subtitle': 'Muvaffaqiyatli yakunlangan loyihalar',
      'details': 'Yaratilgan loyihalar, ularning natijalari, ko‘rgazmalar va tanlovlardagi muvaffaqiyatlar ko‘rsatiladi.',
    },
    {
      'icon': Icons.stars_rounded,
      'title': 'Mukofotlar',
      'subtitle': 'Sovrinlar, medallar va e’tiroflar',
      'details': 'Erishilgan sovrinlar, medallar, faxriy yorliqlar va boshqa e’tiroflar saqlanadi.',
    },
    {
      'icon': Icons.verified_rounded,
      'title': 'Tasdiqlangan yutuqlar',
      'subtitle': 'Tashkilot va mutaxassislar tasdiqlagan natijalar',
      'details': 'Yutuqni kim tasdiqlagani, qaysi tashkilotga tegishli ekani va tasdiqlash sanasi ko‘rsatiladi.',
    },
  ];

  void openSection(BuildContext context, Map<String, dynamic> section) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _AchievementDetailPage(section: section),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        title: const Text(
          'Yutuqlarim va sertifikatlar',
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
                  Icons.emoji_events_rounded,
                  size: 42,
                  color: primaryColor,
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mening yutuqlarim',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Mehnatim, bilimim va erishgan natijalarim tarixi.',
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
            'Yutuqlar yo‘nalishlari',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...sections.map(
                (section) => _AchievementMenuItem(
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
                    'Har bir yutuqning manbasi va tasdiqlanish holati ko‘rsatiladi. Tasdiqlanmagan ma’lumot rasmiy yutuq sifatida belgilanmaydi.',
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

class _AchievementMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AchievementMenuItem({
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

class _AchievementDetailPage extends StatelessWidget {
  final Map<String, dynamic> section;

  const _AchievementDetailPage({required this.section});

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
                  Icons.workspace_premium_outlined,
                  size: 32,
                  color: Colors.grey,
                ),
                SizedBox(height: 10),
                Text(
                  'Hozircha yutuqlar yo‘q',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 5),
                Text(
                  'Yangi natijalarga erishganingizda, tegishli ma’lumotlar shu yerda jamlanadi.',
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
