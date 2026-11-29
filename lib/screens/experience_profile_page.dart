
import 'package:flutter/material.dart';

class ExperienceProfilePage extends StatelessWidget {
  const ExperienceProfilePage({super.key});

  static const Color primaryColor = Color(0xFF3468F5);
  static const Color backgroundColor = Color(0xFFF6F8FC);

  static const List<ExperienceSection> sections = [
    ExperienceSection(
      title: 'Ish va amaliyot tajribam',
      subtitle: 'Barcha ish va amaliyot faoliyatim',
      icon: Icons.work_history_rounded,
    ),
    ExperienceSection(
      title: 'Amaliyot joylari',
      subtitle: 'Amaliyot o‘tagan tashkilotlarim',
      icon: Icons.business_rounded,
    ),
    ExperienceSection(
      title: 'Ish tajribasi',
      subtitle: 'Ishlagan joylarim va lavozimlarim',
      icon: Icons.badge_rounded,
    ),
    ExperienceSection(
      title: 'Bajargan vazifalarim',
      subtitle: 'Bajargan ishlarim va loyihalarim',
      icon: Icons.task_alt_rounded,
    ),
    ExperienceSection(
      title: 'Ish beruvchi yoki rahbar bahosi',
      subtitle: 'Rahbarlar fikri va tavsiyalari',
      icon: Icons.rate_review_rounded,
    ),
    ExperienceSection(
      title: 'Tajriba sertifikatlari',
      subtitle: 'Amaliyot va ish faoliyati hujjatlari',
      icon: Icons.workspace_premium_rounded,
    ),
    ExperienceSection(
      title: 'Tasdiqlangan tajriba',
      subtitle: 'Tashkilot tomonidan tasdiqlangan faoliyat',
      icon: Icons.verified_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Ish va amaliyot tajribam',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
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
                  Icons.rocket_launch_rounded,
                  color: Colors.white,
                  size: 32,
                ),
                SizedBox(height: 12),
                Text(
                  'Kasbiy tajribam',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Amaliyot, ish faoliyati, bajargan vazifalar va '
                      'rahbarlar bahosi shu yerda jamlanadi.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...sections.map(
                (section) => ExperienceSectionCard(
              section: section,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExperienceDetailPage(
                      section: section,
                    ),
                  ),
                );
              },
            ),
          ),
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
                  Icons.info_outline_rounded,
                  color: primaryColor,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'O‘zingiz kiritgan tajriba ma’lumotlari va '
                        'tashkilot yoki rahbar tomonidan tasdiqlangan '
                        'tajriba alohida ko‘rsatiladi.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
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

class ExperienceSection {
  final String title;
  final String subtitle;
  final IconData icon;

  const ExperienceSection({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class ExperienceSectionCard extends StatelessWidget {
  final ExperienceSection section;
  final VoidCallback onTap;

  const ExperienceSectionCard({
    super.key,
    required this.section,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 11),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Color(0xFFE8ECF3)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 7,
        ),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF0FF),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            section.icon,
            color: ExperienceProfilePage.primaryColor,
          ),
        ),
        title: Text(
          section.title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            section.subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: Colors.black45,
        ),
        onTap: onTap,
      ),
    );
  }
}

class ExperienceDetailPage extends StatelessWidget {
  final ExperienceSection section;

  const ExperienceDetailPage({
    super.key,
    required this.section,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExperienceProfilePage.backgroundColor,
      appBar: AppBar(
        title: Text(
          section.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0FF),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Icon(
                  section.icon,
                  size: 42,
                  color: ExperienceProfilePage.primaryColor,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                section.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                section.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              const Icon(
                Icons.folder_open_rounded,
                size: 38,
                color: Colors.black26,
              ),
              const SizedBox(height: 10),
              const Text(
                'Hozircha ma’lumot mavjud emas',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tajriba ma’lumotlari tegishli faoliyat '
                    'boshlanganidan va kerakli ma’lumotlar '
                    'kiritilganidan so‘ng shu yerda ko‘rinadi.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black45,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
