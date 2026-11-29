
import 'package:flutter/material.dart';

class EducationProfilePage extends StatelessWidget {
  const EducationProfilePage({super.key});

  static const Color primaryColor = Color(0xFF3468F5);

  static const List<Map<String, dynamic>> sections = [
    {
      'icon': Icons.play_circle_outline_rounded,
      'title': 'Davom etayotgan kurslar',
      'subtitle': 'Hozir o‘qiyotgan kurslarim va o‘quv jarayonim',
      'details': 'Kurslar, o‘tilgan mavzular va o‘rganish jarayoni shu yerda aks etadi.',
    },
    {
      'icon': Icons.ondemand_video_rounded,
      'title': 'Video darslar',
      'subtitle': 'Ko‘rgan darslarim va tomosha qilish davomiyligi',
      'details': 'Ko‘rilgan video darslar, davom ettirilmagan joylar va haqiqiy tomosha vaqti qayd etiladi.',
    },
    {
      'icon': Icons.assignment_outlined,
      'title': 'Topshiriqlar',
      'subtitle': 'Berilgan va bajarilgan vazifalar',
      'details': 'Topshiriqlar, muddatlar, bajarilish holati va o‘qituvchi fikrlari ko‘rsatiladi.',
    },
    {
      'icon': Icons.upload_file_rounded,
      'title': 'Ishlarni yuklash',
      'subtitle': 'Yuborgan loyihalarim va amaliy ishlarim',
      'details': 'Yuborilgan fayllar, matnlar, kodlar va boshqa amaliy ishlar saqlanadi.',
    },
    {
      'icon': Icons.quiz_outlined,
      'title': 'Test va imtihonlar',
      'subtitle': 'Test natijalari va bilim darajam',
      'details': 'Testlar, imtihonlar, urinishlar va rasmiy natijalar shu yerda jamlanadi.',
    },
    {
      'icon': Icons.school_outlined,
      'title': 'Yakunlangan kurslar',
      'subtitle': 'Tugatgan kurslarim va sertifikatlarim',
      'details': 'Tugatilgan kurslar, yakuniy baholar va berilgan sertifikatlar ko‘rsatiladi.',
    },
    {
      'icon': Icons.auto_stories_rounded,
      'title': 'O‘zlashtirilgan bilimlar',
      'subtitle': 'O‘rgangan mavzularim va bilimlarim',
      'details': 'O‘zlashtirilgan mavzular va bilim darajasi o‘quv natijalariga asoslanib shakllanadi.',
    },
    {
      'icon': Icons.analytics_outlined,
      'title': 'Ta’lim statistikasi',
      'subtitle': 'O‘sishim, faolligim va natijalarim',
      'details': 'O‘qish vaqti, bajarilgan topshiriqlar, test natijalari va rivojlanish dinamikasi ko‘rsatiladi.',
    },
    {
      'icon': Icons.emoji_events_outlined,
      'title': 'Bilim bellashuvlari',
      'subtitle': 'Musobaqalar va olimpiadalardagi ishtirokim',
      'details': 'Ishtirok etilgan bellashuvlar, reytinglar, natijalar va mukofotlar saqlanadi.',
    },
  ];

  void openSection(BuildContext context, Map<String, dynamic> section) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _EducationSectionPage(section: section),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        title: const Text(
          'Ta’lim va bilimlarim',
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
                  Icons.school_rounded,
                  size: 42,
                  color: primaryColor,
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mening ta’lim yo‘lim',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'O‘qish jarayonim va natijalarim bir joyda jamlanadi.',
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
            'Ta’lim bo‘limlari',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...sections.map(
                (section) => _EducationMenuItem(
              icon: section['icon'] as IconData,
              title: section['title'] as String,
              subtitle: section['subtitle'] as String,
              onTap: () => openSection(context, section),
            ),
          ),
        ],
      ),
    );
  }
}

class _EducationMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _EducationMenuItem({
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

class _EducationSectionPage extends StatelessWidget {
  final Map<String, dynamic> section;

  const _EducationSectionPage({required this.section});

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
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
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
                    'O‘quv faoliyatingiz boshlangach, tegishli ma’lumotlar shu yerda avtomatik ko‘rinadi.',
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
      ),
    );
  }
}
