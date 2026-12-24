
import 'package:flutter/material.dart';

class ResumeProfilePage extends StatelessWidget {
  const ResumeProfilePage({super.key});

  static const Color primaryColor = Color(0xFF3468F5);

  static const List<ResumeSection> sections = [
    ResumeSection(
      title: 'Umumiy resume',
      subtitle: 'Kasbiy profilingizning umumiy ko‘rinishi',
      icon: Icons.description_outlined,
      description: 'Ta’lim, ko‘nikmalar, loyihalar va tajribangiz asosida shakllanadigan yagona resume.',
    ),
    ResumeSection(
      title: 'Shaxsiy ma’lumotlar',
      subtitle: 'Ism, aloqa va asosiy ma’lumotlar',
      icon: Icons.person_outline,
      description: 'Shaxsiy profilingizdagi tasdiqlangan va foydalanishga ruxsat berilgan ma’lumotlar.',
    ),
    ResumeSection(
      title: 'Ta’lim va bilimlar',
      subtitle: 'Kurslar va o‘zlashtirilgan bilimlar',
      icon: Icons.school_outlined,
      description: 'O‘qigan kurslaringiz, ta’lim natijalaringiz va yakunlangan dasturlar.',
    ),
    ResumeSection(
      title: 'Ko‘nikmalar',
      subtitle: 'Texnik va amaliy qobiliyatlar',
      icon: Icons.psychology_outlined,
      description: 'O‘zlashtirgan va mentor yoki o‘quv markazi tomonidan tasdiqlangan ko‘nikmalar.',
    ),
    ResumeSection(
      title: 'Loyihalar',
      subtitle: 'Shaxsiy va jamoaviy ishlar',
      icon: Icons.work_outline,
      description: 'Yaratgan loyihalaringiz, vazifalaringiz va portfolio materiallari.',
    ),
    ResumeSection(
      title: 'Yutuqlar va sertifikatlar',
      subtitle: 'Diplom, mukofot va natijalar',
      icon: Icons.workspace_premium_outlined,
      description: 'Sertifikatlar, diplomlar, olimpiada va musobaqa natijalari.',
    ),
    ResumeSection(
      title: 'Ish va amaliyot tajribasi',
      subtitle: 'Amaliyot va bajarilgan vazifalar',
      icon: Icons.business_center_outlined,
      description: 'Ish joylari, amaliyot muddati, bajarilgan vazifalar va tasdiqlangan tajriba.',
    ),
    ResumeSection(
      title: 'Tavsiyanomalar',
      subtitle: 'Mentor va tashkilotlar fikri',
      icon: Icons.recommend_outlined,
      description: 'Mentorlar, o‘quv markazlari va tashkilotlar tomonidan berilgan tavsiyalar.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        title: const Text(
          'Mening resume’im',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildIntroCard(),
          const SizedBox(height: 20),
          const Text(
            'Resume bo‘limlari',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...sections.map(
                (section) => ResumeSectionCard(
              section: section,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResumeDetailPage(section: section),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          _buildPrivacyCard(),
        ],
      ),
    );
  }

  Widget _buildIntroCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.description_outlined, color: Colors.white, size: 34),
          SizedBox(height: 14),
          Text(
            'Mening kasbiy resume’im',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'BilimHub orqali to‘plagan bilimlaringiz, loyihalaringiz va tajribangizni yagona professional profilda jamlang.',
            style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.privacy_tip_outlined, color: primaryColor, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Resume ma’lumotlaringiz maxfiyligi sizning nazoratingizda bo‘ladi. Ish beruvchi yoki boshqa foydalanuvchilarga faqat o‘zingiz ruxsat bergan ma’lumotlar ko‘rsatiladi.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ResumeSection {
  final String title;
  final String subtitle;
  final IconData icon;
  final String description;

  const ResumeSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.description,
  });
}

class ResumeSectionCard extends StatelessWidget {
  final ResumeSection section;
  final VoidCallback onTap;

  const ResumeSectionCard({
    super.key,
    required this.section,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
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
            color: ResumeProfilePage.primaryColor,
          ),
        ),
        title: Text(
          section.title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(section.subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}

class ResumeDetailPage extends StatelessWidget {
  final ResumeSection section;

  const ResumeDetailPage({
    super.key,
    required this.section,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        title: Text(section.title),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Icon(
                    section.icon,
                    size: 42,
                    color: ResumeProfilePage.primaryColor,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    section.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    section.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.folder_open_outlined,
                        size: 48,
                        color: Color(0xFF94A3B8),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Hozircha ma’lumot mavjud emas',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Bu bo‘limdagi ma’lumotlar tegishli profil bo‘limlari va backend bilan bog‘langandan so‘ng avtomatik shakllantiriladi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
