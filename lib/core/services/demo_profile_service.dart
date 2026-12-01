
import 'package:shared_preferences/shared_preferences.dart';

class DemoProfileService {
  DemoProfileService._();

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    // Demo profil avval o'rnatilgan bo'lsa, qayta yozmaymiz.
    if (prefs.getBool('isDemoMode') == true) return;

    // Namunaviy o'quvchi profili.
    await prefs.setString('name', 'Azizbek');
    await prefs.setString('surname', 'Karimov');
    await prefs.setString('educationLevel', 'Maktab o‘quvchisi');
    await prefs.setString('birthDate', '12.04.2012');
    await prefs.setString(
      'about',
      'Men BilimHub o‘quvchisiman. Dasturlash, matematika '
          'va robototexnikaga qiziqaman. Kelajakda yaxshi dasturchi '
          'bo‘lishni xohlayman.',
    );

    await prefs.setBool('isDemoMode', true);
    await prefs.setString('demoUserRole', 'student');
  }
}
