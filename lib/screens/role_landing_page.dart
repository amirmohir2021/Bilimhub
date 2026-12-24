import 'package:flutter/material.dart';

import '../data/models/user_model.dart';
import '../data/models/user_role.dart';
import 'main_screen.dart';

class RoleLandingPage extends StatefulWidget {
  final UserModel user;
  final Future<void> Function() onSignOut;

  const RoleLandingPage({
    super.key,
    required this.user,
    required this.onSignOut,
  });

  @override
  State<RoleLandingPage> createState() => _RoleLandingPageState();
}

class _RoleLandingPageState extends State<RoleLandingPage> {
  UserRole? selectedRole;

  @override
  void initState() {
    super.initState();

    if (widget.user.roles.length == 1) {
      selectedRole = widget.user.roles.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user.roles.isEmpty) {
      return _buildNoRolePage();
    }

    if (selectedRole == UserRole.student) {
      return const MainScreen();
    }

    if (selectedRole == null) {
      return _buildRoleSelectionPage();
    }

    return _buildRoleDashboard(selectedRole!);
  }

  Widget _buildNoRolePage() {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.gpp_bad_outlined, size: 68, color: colors.error),
                const SizedBox(height: 20),
                const Text(
                  'Foydalanuvchi roli aniqlanmadi',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Akkauntingiz uchun hali hech qanday rol '
                  'biriktirilmagan. Administrator bilan bog‘laning.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: widget.onSignOut,
                  icon: const Icon(Icons.logout),
                  label: const Text('Akkauntdan chiqish'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSelectionPage() {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rolni tanlang'),
        actions: [
          IconButton(
            tooltip: 'Chiqish',
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 12),
            const Text(
              'Xush kelibsiz!',
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.user.fullName,
              style: TextStyle(fontSize: 16, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            const Text(
              'Sizning akkauntingizga bir nechta rol biriktirilgan. '
              'Davom etish uchun kerakli rolni tanlang.',
            ),
            const SizedBox(height: 24),
            ...widget.user.roles.map(_buildRoleCard),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleCard(UserRole role) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: Icon(_roleIcon(role), color: colors.primary),
        ),
        title: Text(
          role.displayName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(_roleDescription(role)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 17),
        onTap: () {
          setState(() {
            selectedRole = role;
          });
        },
      ),
    );
  }

  Widget _buildRoleDashboard(UserRole role) {
    final colors = Theme.of(context).colorScheme;
    final features = _featuresForRole(role);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lumio'),
        actions: [
          if (widget.user.roles.length > 1)
            IconButton(
              tooltip: 'Rolni almashtirish',
              onPressed: () {
                setState(() {
                  selectedRole = null;
                });
              },
              icon: const Icon(Icons.switch_account_rounded),
            ),
          IconButton(
            tooltip: 'Chiqish',
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3468F5), Color(0xFF638BFA)],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(_roleIcon(role), color: Colors.white, size: 38),
                  const SizedBox(height: 18),
                  const Text(
                    'Xush kelibsiz!',
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.user.fullName.isEmpty
                        ? 'Lumio foydalanuvchisi'
                        : widget.user.fullName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    role.displayName,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Boshqaruv bo‘limlari',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            ...features.map(
              (feature) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Icon(feature.icon, color: colors.primary),
                  ),
                  title: Text(
                    feature.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(feature.description),
                  ),
                  trailing: const Icon(Icons.lock_outline_rounded, size: 19),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Ushbu boshqaruv bo‘limlari hozircha '
                      'tayyorlanmoqda. Keyingi bosqichlarda '
                      'ularning haqiqiy funksiyalari va '
                      'ma’lumotlar bazasi bilan aloqasi '
                      'ishga tushiriladi.',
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

  IconData _roleIcon(UserRole role) {
    switch (role) {
      case UserRole.student:
        return Icons.school_rounded;
      case UserRole.parent:
        return Icons.family_restroom_rounded;
      case UserRole.teacher:
        return Icons.cast_for_education_rounded;
      case UserRole.mentor:
        return Icons.psychology_rounded;
      case UserRole.centerRepresentative:
        return Icons.business_rounded;
      case UserRole.administrator:
        return Icons.admin_panel_settings_rounded;
    }
  }

  String _roleDescription(UserRole role) {
    switch (role) {
      case UserRole.student:
        return 'Darslar, kurslar va shaxsiy rivojlanish';
      case UserRole.parent:
        return 'Farzandlar va ularning ta’lim jarayoni';
      case UserRole.teacher:
        return 'O‘quvchilar, darslar va topshiriqlar';
      case UserRole.mentor:
        return 'Shogirdlar va rivojlanish jarayoni';
      case UserRole.centerRepresentative:
        return 'Ta’lim markazi faoliyatini boshqarish';
      case UserRole.administrator:
        return 'Platformani boshqarish va nazorat';
    }
  }

  List<_RoleFeature> _featuresForRole(UserRole role) {
    switch (role) {
      case UserRole.student:
        return [];

      case UserRole.parent:
        return const [
          _RoleFeature(
            Icons.child_care_rounded,
            'Farzandlarim',
            'Farzand akkauntlarini bog‘lash va boshqarish.',
          ),
          _RoleFeature(
            Icons.trending_up_rounded,
            'Ta’lim natijalari',
            'O‘zlashtirish va rivojlanish ko‘rsatkichlari.',
          ),
          _RoleFeature(
            Icons.security_rounded,
            'Xavfsizlik va vaqt',
            'Xavfsizlik sozlamalari va foydalanish vaqti.',
          ),
          _RoleFeature(
            Icons.insights_rounded,
            'AI hisobotlar',
            'O‘rganish faoliyati bo‘yicha oylik xulosalar.',
          ),
        ];

      case UserRole.teacher:
        return const [
          _RoleFeature(
            Icons.groups_rounded,
            'Mening o‘quvchilarim',
            'O‘quvchilar va sinflarni boshqarish.',
          ),
          _RoleFeature(
            Icons.assignment_rounded,
            'Topshiriqlar',
            'Topshiriqlar yaratish va tekshirish.',
          ),
          _RoleFeature(
            Icons.quiz_rounded,
            'Imtihonlar',
            'Test va nazorat ishlarini tashkil etish.',
          ),
          _RoleFeature(
            Icons.analytics_rounded,
            'Natijalar',
            'O‘quvchilar bilimini tahlil qilish.',
          ),
        ];

      case UserRole.mentor:
        return const [
          _RoleFeature(
            Icons.people_alt_rounded,
            'Shogirdlarim',
            'Biriktirilgan o‘quvchilar bilan ishlash.',
          ),
          _RoleFeature(
            Icons.lightbulb_rounded,
            'Maslahatlar',
            'Rivojlanish va kasbiy yo‘nalish bo‘yicha yordam.',
          ),
          _RoleFeature(
            Icons.folder_special_rounded,
            'Loyihalar',
            'Shogirdlar loyihalari va natijalari.',
          ),
          _RoleFeature(
            Icons.trending_up_rounded,
            'Rivojlanish',
            'Shogirdlarning o‘sish jarayonini kuzatish.',
          ),
        ];

      case UserRole.centerRepresentative:
        return const [
          _RoleFeature(
            Icons.business_rounded,
            'Markazim',
            'Ta’lim markazi ma’lumotlari.',
          ),
          _RoleFeature(
            Icons.groups_rounded,
            'Guruhlar',
            'O‘quv guruhlari va ro‘yxatlar.',
          ),
          _RoleFeature(
            Icons.school_rounded,
            'O‘qituvchilar',
            'Markaz o‘qituvchilarini boshqarish.',
          ),
          _RoleFeature(
            Icons.bar_chart_rounded,
            'Statistika',
            'Markaz faoliyati va natijalari.',
          ),
        ];

      case UserRole.administrator:
        return const [
          _RoleFeature(
            Icons.people_rounded,
            'Foydalanuvchilar',
            'Platformadagi akkauntlarni boshqarish.',
          ),
          _RoleFeature(
            Icons.admin_panel_settings_rounded,
            'Rollar va ruxsatlar',
            'Foydalanuvchi huquqlarini nazorat qilish.',
          ),
          _RoleFeature(
            Icons.video_library_rounded,
            'Kontent nazorati',
            'Ta’lim materiallari va videolar.',
          ),
          _RoleFeature(
            Icons.analytics_rounded,
            'Platforma statistikasi',
            'Umumiy faoliyat va ko‘rsatkichlar.',
          ),
        ];
    }
  }
}

class _RoleFeature {
  final IconData icon;
  final String title;
  final String description;

  const _RoleFeature(this.icon, this.title, this.description);
}
