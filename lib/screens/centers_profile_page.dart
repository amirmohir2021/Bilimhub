
import 'package:flutter/material.dart';

class CentersProfilePage extends StatelessWidget {
  const CentersProfilePage({super.key});

  static const Color primaryColor = Color(0xFF3468F5);
  static const Color backgroundColor = Color(0xFFF6F8FC);

  final List<Map<String, dynamic>> sections = const [
    {
      'title': 'Mening o‘quv markazlarim',
      'description': 'A’zo bo‘lgan o‘quv markazlarim',
      'icon': Icons.apartment_outlined,
    },
    {
      'title': 'Markaz profili va ma’lumotlari',
      'description': 'Markaz manzili, aloqa va rasmiy ma’lumotlar',
      'icon': Icons.business_outlined,
    },
    {
      'title': 'O‘qiyotgan kurslarim',
      'description': 'Markazlarda qatnashayotgan kurslarim',
      'icon': Icons.menu_book_outlined,
    },
    {
      'title': 'Davomat va qatnashish tarixi',
      'description': 'Darslarga qatnashish va davomad ma’lumotlari',
      'icon': Icons.calendar_month_outlined,
    },
    {
      'title': 'Imtihon va baholash natijalari',
      'description': 'Markaz tomonidan o‘tkazilgan baholashlar',
      'icon': Icons.assessment_outlined,
    },
    {
      'title': 'Markaz sertifikatlari',
      'description': 'O‘quv markazlari bergan sertifikatlar',
      'icon': Icons.workspace_premium_outlined,
    },
    {
      'title': 'Markaz tavsiyanomalari',
      'description': 'Markaz rahbariyati va ustozlar tavsiyalari',
      'icon': Icons.recommend_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'O‘quv markazlarim',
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
                  Icons.school_outlined,
                  color: Colors.white,
                  size: 34,
                ),
                SizedBox(height: 12),
                Text(
                  'Ta’lim yo‘lingiz yagona profilda!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'O‘qigan markazlaringiz, kurslaringiz, '
                      'davomat va natijalaringiz shu yerda jamlanadi.',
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
            'Markaz bo‘limlari',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...sections.map((section) {
            return _CenterSectionCard(
              title: section['title'] as String,
              description: section['description'] as String,
              icon: section['icon'] as IconData,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CenterDetailPage(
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
                    'Markaz tomonidan tasdiqlangan kurslar, '
                        'davomat, baholar va sertifikatlar alohida '
                        'belgilanadi. O‘quvchi kiritgan ma’lumotlar '
                        'rasmiy tasdiq hisoblanmaydi.',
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

class _CenterSectionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const _CenterSectionCard({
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
            color: CentersProfilePage.primaryColor,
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

class CenterDetailPage extends StatelessWidget {
  final String title;
  final String description;

  const CenterDetailPage({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CentersProfilePage.backgroundColor,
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
                  Icons.apartment_outlined,
                  size: 38,
                  color: CentersProfilePage.primaryColor,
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
