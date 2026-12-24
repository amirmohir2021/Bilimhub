import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_localizations.dart';

import 'achievements_profile_page.dart';
import 'centers_profile_page.dart';
import 'edit_profile_page.dart';
import 'education_profile_page.dart';
import 'experience_profile_page.dart';
import 'family_link_page.dart';
import 'freelance_profile_page.dart';
import 'interests_page.dart';
import 'mentors_profile_page.dart';
import 'projects_profile_page.dart';
import 'profile_settings_page.dart';
import 'resume_profile_page.dart';
import 'skills_profile_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color primaryColor = Color(0xFF3468F5);

  String fullName = 'Foydalanuvchi';
  String educationLevel = 'BilimHub a’zosi';
  String birthDate = '';
  String about = '';
  String? photoPath;

  String tr(String uz, String ru, String en) {
    final language = AppLocalizations.languageNotifier.value;

    switch (language) {
      case 'Русский':
        return ru;

      case 'English':
        return en;

      case 'O‘zbek':
      default:
        return uz;
    }
  }

  @override
  void initState() {
    super.initState();

    AppLocalizations.languageNotifier.addListener(_handleLanguageChanged);

    loadProfile();
  }

  void _handleLanguageChanged() {
    if (!mounted) return;

    setState(() {});
  }

  @override
  void dispose() {
    AppLocalizations.languageNotifier.removeListener(_handleLanguageChanged);

    super.dispose();
  }

  Future<void> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      final name = prefs.getString('name') ?? '';
      final surname = prefs.getString('surname') ?? '';
      final savedPhoto = prefs.getString('profilePhotoPath');

      String? validPhoto;

      if (savedPhoto != null &&
          savedPhoto.isNotEmpty &&
          await File(savedPhoto).exists()) {
        validPhoto = savedPhoto;
      }

      if (!mounted) return;

      setState(() {
        fullName = '$name $surname'.trim();

        if (fullName.isEmpty) {
          fullName = tr('Foydalanuvchi', 'Пользователь', 'User');
        }

        educationLevel =
            prefs.getString('educationLevel') ??
            tr('BilimHub a’zosi', 'Участник BilimHub', 'BilimHub member');

        birthDate = prefs.getString('birthDate') ?? '';
        about = prefs.getString('about') ?? '';
        photoPath = validPhoto;
      });
    } catch (e) {
      debugPrint('Profilni yuklashda xatolik: $e');
    }
  }

  Future<void> openEditProfile() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (context) => const EditProfilePage()),
    );

    if (result != null && mounted) {
      setState(() {
        final name = result['name'] ?? '';
        final surname = result['surname'] ?? '';

        fullName = '$name $surname'.trim();

        if (fullName.isEmpty) {
          fullName = tr('Foydalanuvchi', 'Пользователь', 'User');
        }

        educationLevel =
            result['educationLevel'] ??
            tr('BilimHub a’zosi', 'Участник BilimHub', 'BilimHub member');

        birthDate = result['birthDate'] ?? '';
        about = result['about'] ?? '';

        final savedPhoto = result['photoPath'] ?? '';
        photoPath = savedPhoto.isEmpty ? null : savedPhoto;
      });
    }
  }

  void openFamilyLink() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FamilyLinkPage()),
    );
  }

  void openInterests() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const InterestsPage()),
    );
  }

  void openEducation() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EducationProfilePage()),
    );
  }

  void openSkills() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SkillsProfilePage()),
    );
  }

  void openAchievements() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AchievementsProfilePage()),
    );
  }

  void openProjects() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProjectsProfilePage()),
    );
  }

  void openMentors() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MentorsProfilePage()),
    );
  }

  void openCenters() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CentersProfilePage()),
    );
  }

  void openExperience() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ExperienceProfilePage()),
    );
  }

  void openFreelance() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FreelanceProfilePage()),
    );
  }

  void openResume() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ResumeProfilePage()),
    );
  }

  void openProfileSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileSettingsPage()),
    );
  }

  Widget buildProfileAvatar() {
    final hasPhoto = photoPath != null && File(photoPath!).existsSync();

    return CircleAvatar(
      radius: 42,
      backgroundColor: const Color(0xFFE5EDFF),
      backgroundImage: hasPhoto ? FileImage(File(photoPath!)) : null,
      child: hasPhoto
          ? null
          : const Icon(Icons.person, size: 48, color: primaryColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr('Mening profilim', 'Мой профиль', 'My Profile'),
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  buildProfileAvatar(),

                  const SizedBox(height: 12),

                  Text(
                    fullName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    educationLevel,
                    style: const TextStyle(color: Colors.grey),
                  ),

                  if (birthDate.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${tr('Tug‘ilgan sana', 'Дата рождения', 'Date of birth')}: $birthDate',
                    ),
                  ],

                  if (about.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(about, textAlign: TextAlign.center),
                  ],

                  const SizedBox(height: 18),

                  OutlinedButton.icon(
                    onPressed: openEditProfile,
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(
                      tr(
                        'Profilni tahrirlash',
                        'Редактировать профиль',
                        'Edit profile',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Text(
              tr('Mening rivojlanishim', 'Моё развитие', 'My Development'),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            _ProfileItem(
              icon: Icons.explore_rounded,
              title: tr('Qiziqishlarim', 'Мои интересы', 'My Interests'),
              subtitle: tr(
                'Men yoqtirgan yo‘nalishlar va mavzular',
                'Интересующие меня направления и темы',
                'Topics and areas I am interested in',
              ),
              onTap: openInterests,
            ),

            _ProfileItem(
              icon: Icons.school_rounded,
              title: tr(
                'Ta’lim va bilimlarim',
                'Образование и знания',
                'Education and Knowledge',
              ),
              subtitle: tr(
                'Kurslar va o‘zlashtirilgan bilimlar',
                'Курсы и полученные знания',
                'Courses and acquired knowledge',
              ),
              onTap: openEducation,
            ),

            _ProfileItem(
              icon: Icons.psychology_rounded,
              title: tr('Ko‘nikmalarim', 'Мои навыки', 'My Skills'),
              subtitle: tr(
                'Bilim va amaliy qobiliyatlar',
                'Знания и практические способности',
                'Knowledge and practical abilities',
              ),
              onTap: openSkills,
            ),

            _ProfileItem(
              icon: Icons.folder_special_outlined,
              title: tr('Loyihalarim', 'Мои проекты', 'My Projects'),
              subtitle: tr(
                'Shaxsiy va jamoaviy loyihalarim',
                'Личные и командные проекты',
                'Personal and team projects',
              ),
              onTap: openProjects,
            ),

            _ProfileItem(
              icon: Icons.emoji_events_rounded,
              title: tr(
                'Yutuqlarim va sertifikatlar',
                'Достижения и сертификаты',
                'Achievements and Certificates',
              ),
              subtitle: tr(
                'Diplomlar, sertifikatlar va natijalar',
                'Дипломы, сертификаты и результаты',
                'Diplomas, certificates and results',
              ),
              onTap: openAchievements,
            ),

            _ProfileItem(
              icon: Icons.people_alt_outlined,
              title: tr(
                'Mentorlarim va tavsiyalar',
                'Мои наставники и рекомендации',
                'My Mentors and Recommendations',
              ),
              subtitle: tr(
                'Mentorlar, baholar va tavsiyanomalar',
                'Наставники, оценки и рекомендации',
                'Mentors, reviews and recommendations',
              ),
              onTap: openMentors,
            ),

            _ProfileItem(
              icon: Icons.apartment_rounded,
              title: tr(
                'O‘quv markazlarim',
                'Мои учебные центры',
                'My Learning Centers',
              ),
              subtitle: tr(
                'Kurslar, davomat va markaz natijalari',
                'Курсы, посещаемость и результаты центра',
                'Courses, attendance and center results',
              ),
              onTap: openCenters,
            ),

            _ProfileItem(
              icon: Icons.work_rounded,
              title: tr(
                'Ish va amaliyot tajribam',
                'Опыт работы и практики',
                'Work and Internship Experience',
              ),
              subtitle: tr(
                'Ish joylari va kasbiy tajriba',
                'Места работы и профессиональный опыт',
                'Workplaces and professional experience',
              ),
              onTap: openExperience,
            ),

            _ProfileItem(
              icon: Icons.handshake_outlined,
              title: tr(
                'Freelance va hamkorlik',
                'Фриланс и сотрудничество',
                'Freelance and Collaboration',
              ),
              subtitle: tr(
                'Buyurtmalar, hamkorlik va daromadlar',
                'Заказы, сотрудничество и доходы',
                'Orders, collaboration and earnings',
              ),
              onTap: openFreelance,
            ),

            _ProfileItem(
              icon: Icons.description_rounded,
              title: tr('Mening resume’im', 'Моё резюме', 'My Resume'),
              subtitle: tr(
                'Shaxsiy portfolio va tavsifnoma',
                'Личное портфолио и описание',
                'Personal portfolio and profile',
              ),
              onTap: openResume,
            ),

            _ProfileItem(
              icon: Icons.family_restroom_rounded,
              title: tr(
                'Oila bilan bog‘lanish',
                'Связь с семьёй',
                'Family Connection',
              ),
              subtitle: tr(
                'Ota-ona va farzand profillari',
                'Профили родителей и детей',
                'Parent and child profiles',
              ),
              onTap: openFamilyLink,
            ),

            const SizedBox(height: 10),

            _ProfileItem(
              icon: Icons.settings_rounded,
              title: tr(
                'Profil sozlamalari',
                'Настройки профиля',
                'Profile Settings',
              ),
              subtitle: tr(
                'Maxfiylik, til, mavzu va xavfsizlik',
                'Конфиденциальность, язык, тема и безопасность',
                'Privacy, language, theme and security',
              ),
              onTap: openProfileSettings,
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _ProfileItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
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
