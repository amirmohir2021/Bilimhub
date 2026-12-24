
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/bilimhub_app.dart';
import 'core/config/supabase_config.dart';
import 'core/localization/app_localizations.dart';
import 'core/services/demo_profile_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Saqlangan ilova tilini yuklash.
  await AppLocalizations.loadSavedLanguage();

  // Namunaviy o'quvchi profilini tayyorlash.
  await DemoProfileService.initialize();

  // Supabase faqat konfiguratsiya mavjud bo'lsa ishga tushadi.
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
  }

  runApp(const BilimHubApp());
}
