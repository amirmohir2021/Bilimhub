import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/app_theme.dart';
import '../core/localization/app_localizations.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  static const Color primaryColor = Color(0xFF3468F5);

  String privacy = 'Cheklangan';
  String language = 'O‘zbek';
  String theme = 'Tizim bo‘yicha';

  bool showEducation = true;
  bool showInterests = true;
  bool showProjects = true;
  bool showAchievements = true;
  bool allowMessages = false;

  bool courseNotifications = true;
  bool taskNotifications = true;
  bool communityNotifications = true;
  bool familyNotifications = true;
  bool securityNotifications = true;

  bool isLoading = true;

  String get currentLanguage => AppLocalizations.language;

  String tr(String uz, String ru, String en) {
    switch (currentLanguage) {
      case 'Русский':
        return ru;
      case 'English':
        return en;
      default:
        return uz;
    }
  }

  String translateOption(String value) {
    switch (value) {
      case 'Yopiq':
        return tr('Yopiq', 'Закрытый', 'Private');
      case 'Cheklangan':
        return tr('Cheklangan', 'Ограниченный', 'Limited');
      case 'Ochiq':
        return tr('Ochiq', 'Открытый', 'Public');
      case 'Tizim bo‘yicha':
        return tr('Tizim bo‘yicha', 'Как в системе', 'System default');
      case 'Yorug‘':
        return tr('Yorug‘', 'Светлая', 'Light');
      case 'Qorong‘i':
        return tr('Qorong‘i', 'Тёмная', 'Dark');
      case 'O‘zbek':
      case 'Русский':
      case 'English':
        return value;
      default:
        return value;
    }
  }

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        privacy = prefs.getString('profilePrivacy') ?? 'Cheklangan';
        language = prefs.getString('appLanguage') ?? 'O‘zbek';
        theme = prefs.getString('appTheme') ?? 'Tizim bo‘yicha';

        showEducation = prefs.getBool('privacyEducation') ?? true;
        showInterests = prefs.getBool('privacyInterests') ?? true;
        showProjects = prefs.getBool('privacyProjects') ?? true;
        showAchievements = prefs.getBool('privacyAchievements') ?? true;
        allowMessages = prefs.getBool('privacyMessages') ?? false;

        courseNotifications = prefs.getBool('notifyCourses') ?? true;
        taskNotifications = prefs.getBool('notifyTasks') ?? true;
        communityNotifications = prefs.getBool('notifyCommunity') ?? true;
        familyNotifications = prefs.getBool('notifyFamily') ?? true;
        securityNotifications = prefs.getBool('notifySecurity') ?? true;

        isLoading = false;
      });
    } catch (e) {
      debugPrint('Sozlamalarni yuklashda xatolik: $e');

      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> saveString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (e) {
      debugPrint('Sozlamani saqlashda xatolik: $e');
    }
  }

  Future<void> saveBool(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (e) {
      debugPrint('Sozlamani saqlashda xatolik: $e');
    }
  }

  void showInfo(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr('Tushunarli', 'Понятно', 'Got it')),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10, left: 4),
      child: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget settingsCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }

  Widget choiceTile({
    required IconData icon,
    required String title,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: primaryColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(translateOption(value)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        final selected = await showDialog<String>(
          context: context,
          builder: (dialogContext) {
            return SimpleDialog(
              title: Text(title),
              children: [
                RadioGroup<String>(
                  groupValue: value,
                  onChanged: (newValue) {
                    if (newValue != null) {
                      Navigator.pop(dialogContext, newValue);
                    }
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: options.map((option) {
                      return RadioListTile<String>(
                        value: option,
                        title: Text(translateOption(option)),
                        activeColor: primaryColor,
                      );
                    }).toList(),
                  ),
                ),
              ],
            );
          },
        );

        if (selected != null && mounted) {
          onChanged(selected);
        }
      },
    );
  }

  Widget privacySwitch({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon, color: primaryColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle),
      value: value,
      activeThumbColor: primaryColor,
      onChanged: onChanged,
    );
  }

  Widget notificationTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      value: value,
      activeThumbColor: primaryColor,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle),
      onChanged: onChanged,
    );
  }

  Widget privacySettings() {
    return settingsCard(
      children: [
        choiceTile(
          icon: Icons.visibility_outlined,
          title: tr(
            'Profil ko‘rinishi',
            'Видимость профиля',
            'Profile visibility',
          ),
          value: privacy,
          options: const ['Yopiq', 'Cheklangan', 'Ochiq'],
          onChanged: (value) async {
            setState(() => privacy = value);
            await saveString('profilePrivacy', value);
          },
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              tr(
                'Profil ma’lumotlari',
                'Данные профиля',
                'Profile information',
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        privacySwitch(
          icon: Icons.school_outlined,
          title: tr(
            'Ta’lim va natijalarim',
            'Обучение и результаты',
            'Learning and results',
          ),
          subtitle: tr(
            'O‘quv jarayoni va erishilgan natijalar',
            'Учебный процесс и достигнутые результаты',
            'Learning progress and achieved results',
          ),
          value: showEducation,
          onChanged: (value) async {
            setState(() => showEducation = value);
            await saveBool('privacyEducation', value);
          },
        ),
        const Divider(height: 1),
        privacySwitch(
          icon: Icons.interests_outlined,
          title: tr('Qiziqishlarim', 'Мои интересы', 'My interests'),
          subtitle: tr(
            'Qiziqish va tanlangan yo‘nalishlar',
            'Интересы и выбранные направления',
            'Interests and selected topics',
          ),
          value: showInterests,
          onChanged: (value) async {
            setState(() => showInterests = value);
            await saveBool('privacyInterests', value);
          },
        ),
        const Divider(height: 1),
        privacySwitch(
          icon: Icons.folder_open_outlined,
          title: tr('Loyihalarim', 'Мои проекты', 'My projects'),
          subtitle: tr(
            'Yaratgan loyihalaringiz va ishlaringiz',
            'Созданные вами проекты и работы',
            'Projects and work you have created',
          ),
          value: showProjects,
          onChanged: (value) async {
            setState(() => showProjects = value);
            await saveBool('privacyProjects', value);
          },
        ),
        const Divider(height: 1),
        privacySwitch(
          icon: Icons.workspace_premium_outlined,
          title: tr(
            'Yutuqlarim va sertifikatlarim',
            'Мои достижения и сертификаты',
            'My achievements and certificates',
          ),
          subtitle: tr(
            'Sertifikatlar, mukofotlar va yutuqlar',
            'Сертификаты, награды и достижения',
            'Certificates, awards and achievements',
          ),
          value: showAchievements,
          onChanged: (value) async {
            setState(() => showAchievements = value);
            await saveBool('privacyAchievements', value);
          },
        ),
        const Divider(height: 1),
        privacySwitch(
          icon: Icons.chat_bubble_outline,
          title: tr(
            'Xabar olishga ruxsat',
            'Разрешить сообщения',
            'Allow messages',
          ),
          subtitle: tr(
            'Boshqa foydalanuvchilar sizga xabar yuborishiga ruxsat berish',
            'Разрешить другим пользователям отправлять вам сообщения',
            'Allow other users to send you messages',
          ),
          value: allowMessages,
          onChanged: (value) async {
            setState(() => allowMessages = value);
            await saveBool('privacyMessages', value);
          },
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.shield_outlined, color: primaryColor),
          title: Text(
            tr(
              'Maxfiylik va xavfsizlik',
              'Конфиденциальность и безопасность',
              'Privacy and safety',
            ),
          ),
          subtitle: Text(
            tr(
              'Bu tanlovlar hozircha qurilmada saqlanadi. Boshqa foydalanuvchilarga ko‘rinishni boshqarish server tizimi ulangandan keyin kuchga kiradi. Bolalar xavfsizligi uchun qo‘shimcha cheklovlar qo‘llanadi.',
              'Эти настройки пока сохраняются на устройстве. Управление видимостью для других пользователей заработает после подключения сервера. Для безопасности детей будут действовать дополнительные ограничения.',
              'These settings are currently saved on this device. Visibility controls for other users will take effect after the server is connected. Additional protections will apply for children.',
            ),
          ),
          onTap: () => showInfo(
            tr('Maxfiylik haqida', 'О конфиденциальности', 'About privacy'),
            tr(
              'Profilingizni yopiq, cheklangan yoki ochiq holatda saqlashingiz mumkin. Har bir ma’lumot turini alohida boshqarish ham mumkin. Bolalarning shaxsiy ma’lumotlari va xavfsizligi ustuvor hisoblanadi.',
              'Вы можете сделать профиль закрытым, ограниченным или открытым. Каждый тип данных также можно настраивать отдельно. Личные данные и безопасность детей имеют приоритет.',
              'You can keep your profile private, limited, or public. Each type of information can also be controlled separately. Children’s personal information and safety take priority.',
            ),
          ),
        ),
      ],
    );
  }

  Widget languageAndThemeSettings() {
    return settingsCard(
      children: [
        choiceTile(
          icon: Icons.language,
          title: tr('Ilova tili', 'Язык приложения', 'App language'),
          value: language,
          options: const ['O‘zbek', 'Русский', 'English'],
          onChanged: (value) async {
            try {
              await AppLocalizations.updateLanguage(value);

              if (!mounted) return;

              setState(() {
                language = value;
              });
            } catch (e) {
              debugPrint('Tilni o‘zgartirishda xatolik: $e');

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Til sozlamasini saqlab bo‘lmadi.'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
        const Divider(height: 1),
        choiceTile(
          icon: Icons.palette_outlined,
          title: tr('Ilova mavzusi', 'Тема приложения', 'App theme'),
          value: theme,
          options: const ['Tizim bo‘yicha', 'Yorug‘', 'Qorong‘i'],
          onChanged: (value) async {
            setState(() => theme = value);
            await AppTheme.updateTheme(value);
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Text(
            tr(
              'Mavzu va til tanlovi saqlanadi.',
              'Выбор темы и языка сохраняется.',
              'Your theme and language choices are saved.',
            ),
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget notificationSettings() {
    return settingsCard(
      children: [
        notificationTile(
          title: tr(
            'Ta’lim va kurslar',
            'Обучение и курсы',
            'Learning and courses',
          ),
          subtitle: tr(
            'Yangi darslar va kurs yangiliklari',
            'Новые уроки и новости курсов',
            'New lessons and course updates',
          ),
          value: courseNotifications,
          onChanged: (value) async {
            setState(() => courseNotifications = value);
            await saveBool('notifyCourses', value);
          },
        ),
        const Divider(height: 1),
        notificationTile(
          title: tr(
            'Topshiriqlar va imtihonlar',
            'Задания и экзамены',
            'Tasks and exams',
          ),
          subtitle: tr(
            'Vazifalar va imtihon muddatlari',
            'Задания и сроки экзаменов',
            'Task and exam deadlines',
          ),
          value: taskNotifications,
          onChanged: (value) async {
            setState(() => taskNotifications = value);
            await saveBool('notifyTasks', value);
          },
        ),
        const Divider(height: 1),
        notificationTile(
          title: tr('Hamjamiyat', 'Сообщество', 'Community'),
          subtitle: tr(
            'Loyihalar va muhokamalar',
            'Проекты и обсуждения',
            'Projects and discussions',
          ),
          value: communityNotifications,
          onChanged: (value) async {
            setState(() => communityNotifications = value);
            await saveBool('notifyCommunity', value);
          },
        ),
        const Divider(height: 1),
        notificationTile(
          title: tr(
            'Oila bilan bog‘liq xabarlar',
            'Семейные уведомления',
            'Family notifications',
          ),
          subtitle: tr(
            'Ota-ona va farzandga oid xabarlar',
            'Сообщения для родителей и детей',
            'Parent and child related messages',
          ),
          value: familyNotifications,
          onChanged: (value) async {
            setState(() => familyNotifications = value);
            await saveBool('notifyFamily', value);
          },
        ),
        const Divider(height: 1),
        notificationTile(
          title: tr(
            'Xavfsizlik xabarlari',
            'Уведомления безопасности',
            'Security notifications',
          ),
          subtitle: tr(
            'Hisob va xavfsizlik ogohlantirishlari',
            'Предупреждения об аккаунте и безопасности',
            'Account and security alerts',
          ),
          value: securityNotifications,
          onChanged: (value) async {
            setState(() => securityNotifications = value);
            await saveBool('notifySecurity', value);
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Text(
            tr(
              'Bu yerda bildirishnoma afzalliklari saqlanadi. Haqiqiy push-xabarlar keyin ulanadi.',
              'Здесь сохраняются настройки уведомлений. Реальные push-уведомления будут подключены позже.',
              'Notification preferences are saved here. Actual push notifications will be connected later.',
            ),
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget securitySettings() {
    return settingsCard(
      children: [
        ListTile(
          leading: const Icon(Icons.devices_outlined, color: primaryColor),
          title: Text(tr('Qurilmalarim', 'Мои устройства', 'My devices')),
          subtitle: Text(
            tr(
              'Hisobingizga ulangan qurilmalarni boshqarish',
              'Управление устройствами, подключёнными к аккаунту',
              'Manage devices connected to your account',
            ),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showInfo(
            tr('Qurilmalarim', 'Мои устройства', 'My devices'),
            tr(
              'Ulangan qurilmalarni ko‘rish va ulardan chiqish imkoniyatlari backend ulangandan keyin ishlaydi.',
              'Просмотр подключённых устройств и выход из них станут доступны после подключения сервера.',
              'Viewing connected devices and signing out of them will be available after the backend is connected.',
            ),
          ),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.lock_outline, color: primaryColor),
          title: Text(
            tr('Hisobni himoyalash', 'Защита аккаунта', 'Protect account'),
          ),
          subtitle: Text(
            tr(
              'Kirish va parol xavfsizligi',
              'Безопасность входа и пароля',
              'Login and password security',
            ),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showInfo(
            tr(
              'Hisob xavfsizligi',
              'Безопасность аккаунта',
              'Account security',
            ),
            tr(
              'SMS orqali tasdiqlash, parolni tiklash va yangi qurilmadan kirishni tasdiqlash autentifikatsiya serveri bilan ulanadi.',
              'Подтверждение по SMS, восстановление пароля и подтверждение входа с нового устройства будут подключены через сервер авторизации.',
              'SMS verification, password recovery, and approval of new device sign-ins will be connected through the authentication server.',
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          tr('Profil sozlamalari', 'Настройки профиля', 'Profile settings'),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                sectionTitle(tr('Maxfiylik', 'Конфиденциальность', 'Privacy')),
                privacySettings(),

                sectionTitle(
                  tr(
                    'Til va ko‘rinish',
                    'Язык и оформление',
                    'Language and appearance',
                  ),
                ),
                languageAndThemeSettings(),

                sectionTitle(
                  tr('Bildirishnomalar', 'Уведомления', 'Notifications'),
                ),
                notificationSettings(),

                sectionTitle(
                  tr(
                    'Hisob xavfsizligi',
                    'Безопасность аккаунта',
                    'Account security',
                  ),
                ),
                securitySettings(),

                const SizedBox(height: 24),
                Center(
                  child: Text(
                    'BilimHub • ${tr('Profil sozlamalari', 'Настройки профиля', 'Profile settings')}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
    );
  }
}
