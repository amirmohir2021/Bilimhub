import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLocalizations {
  AppLocalizations._();

  static final ValueNotifier<String> languageNotifier = ValueNotifier<String>(
    'O‘zbek',
  );

  static String get language => languageNotifier.value;

  static Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('appLanguage') ?? 'O‘zbek';

    languageNotifier.value = _normalizeLanguage(saved);
  }

  static Future<void> updateLanguage(String value) async {
    final normalized = _normalizeLanguage(value);
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setString('appLanguage', normalized);

    if (!saved) {
      throw Exception('Til sozlamasini saqlab bo‘lmadi.');
    }

    languageNotifier.value = normalized;
  }

  static String _normalizeLanguage(String value) {
    if (value == 'Русский' || value == 'ru') {
      return 'Русский';
    }

    if (value == 'English' || value == 'en') {
      return 'English';
    }

    return 'O‘zbek';
  }

  static String text(String key) {
    final translations = _translations[language]!;
    return translations[key] ?? _translations['O‘zbek']![key] ?? key;
  }

  static const Map<String, Map<String, String>> _translations = {
    'O‘zbek': {
      'home': 'Bosh sahifa',
      'discover': 'Kashfiyot',
      'education': 'Ta’lim',
      'community': 'Hamjamiyat',
      'profile': 'Profil',
      'hello': 'Assalomu alaykum! 👋',
      'learn_today': 'Bugun nimalarni o‘rganamiz?',
      'search_hint': 'Kurs yoki mavzu qidirish...',
      'learning_time': 'Bilim olish vaqti!',
      'learning_banner': 'O‘rgan, yarat va o‘z iste’dodingni kashf et.',
      'directions': 'Yo‘nalishlar',
      'choose_direction': 'O‘zingga yoqqan yo‘nalishni tanla',
      'programming': 'Dasturlash',
      'mathematics': 'Matematika',
      'nature': 'Tabiat',
      'art': 'San’at',
      'robotics': 'Robototexnika',
      'books': 'Kitoblar',
      'recommended_courses': 'Tavsiya etilgan kurslar',
      'interesting_for_you': 'Senga qiziqarli bo‘lishi mumkin',
      'programming_basics': 'Dasturlash asoslari',
      'beginner_level': 'Boshlang‘ich daraja',
      'math_world': 'Matematika olami',
      'interesting_problems': 'Qiziqarli masalalar',
      'discover_subtitle': 'Yangi qiziqishlar va imkoniyatlarni kashf et!',
      'education_subtitle': 'Bilim olishni bugundan boshlaymiz!',
      'community_subtitle': 'Do‘stlar bilan birgalikda o‘rganamiz!',
      'my_profile': 'Mening profilim',
      'profile_settings': 'Profil sozlamalari',
      'privacy': 'Maxfiylik',
      'appearance': 'Til va ko‘rinish',
      'notifications': 'Bildirishnomalar',
      'account_security': 'Hisob xavfsizligi',
      'app_language': 'Ilova tili',
      'app_theme': 'Ilova mavzusi',
      'closed': 'Yopiq',
      'limited': 'Cheklangan',
      'open': 'Ochiq',
      'system': 'Tizim bo‘yicha',
      'light': 'Yorug‘',
      'dark': 'Qorong‘i',
    },
    'Русский': {
      'home': 'Главная',
      'discover': 'Открытия',
      'education': 'Обучение',
      'community': 'Сообщество',
      'profile': 'Профиль',
      'hello': 'Здравствуйте! 👋',
      'learn_today': 'Чему будем учиться сегодня?',
      'search_hint': 'Поиск курса или темы...',
      'learning_time': 'Время учиться!',
      'learning_banner': 'Учись, создавай и раскрывай свои таланты.',
      'directions': 'Направления',
      'choose_direction': 'Выбери интересующее направление',
      'programming': 'Программирование',
      'mathematics': 'Математика',
      'nature': 'Природа',
      'art': 'Искусство',
      'robotics': 'Робототехника',
      'books': 'Книги',
      'recommended_courses': 'Рекомендуемые курсы',
      'interesting_for_you': 'Может быть интересно',
      'programming_basics': 'Основы программирования',
      'beginner_level': 'Начальный уровень',
      'math_world': 'Мир математики',
      'interesting_problems': 'Интересные задачи',
      'discover_subtitle': 'Открывай новые интересы и возможности!',
      'education_subtitle': 'Начни получать знания уже сегодня!',
      'community_subtitle': 'Учись вместе с друзьями!',
      'my_profile': 'Мой профиль',
      'profile_settings': 'Настройки профиля',
      'privacy': 'Конфиденциальность',
      'appearance': 'Язык и оформление',
      'notifications': 'Уведомления',
      'account_security': 'Безопасность аккаунта',
      'app_language': 'Язык приложения',
      'app_theme': 'Тема приложения',
      'closed': 'Закрытый',
      'limited': 'Ограниченный',
      'open': 'Открытый',
      'system': 'Как в системе',
      'light': 'Светлая',
      'dark': 'Тёмная',
    },
    'English': {
      'home': 'Home',
      'discover': 'Discover',
      'education': 'Learning',
      'community': 'Community',
      'profile': 'Profile',
      'hello': 'Hello! 👋',
      'learn_today': 'What shall we learn today?',
      'search_hint': 'Search courses or topics...',
      'learning_time': 'Time to learn!',
      'learning_banner': 'Learn, create, and discover your talents.',
      'directions': 'Explore categories',
      'choose_direction': 'Choose a topic you like',
      'programming': 'Programming',
      'mathematics': 'Mathematics',
      'nature': 'Nature',
      'art': 'Art',
      'robotics': 'Robotics',
      'books': 'Books',
      'recommended_courses': 'Recommended courses',
      'interesting_for_you': 'You might be interested',
      'programming_basics': 'Programming basics',
      'beginner_level': 'Beginner level',
      'math_world': 'World of mathematics',
      'interesting_problems': 'Fun problems',
      'discover_subtitle': 'Discover new interests and opportunities!',
      'education_subtitle': 'Start learning today!',
      'community_subtitle': 'Learn together with friends!',
      'my_profile': 'My profile',
      'profile_settings': 'Profile settings',
      'privacy': 'Privacy',
      'appearance': 'Language and appearance',
      'notifications': 'Notifications',
      'account_security': 'Account security',
      'app_language': 'App language',
      'app_theme': 'App theme',
      'closed': 'Private',
      'limited': 'Limited',
      'open': 'Public',
      'system': 'System default',
      'light': 'Light',
      'dark': 'Dark',
    },
  };
}
