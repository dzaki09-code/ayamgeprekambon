import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
<<<<<<< HEAD
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
=======
import 'package:supabase_flutter/supabase_flutter.dart';
>>>>>>> dzaki

import 'config/supabase_config.dart';
import 'screens/splash_screen.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
<<<<<<< HEAD
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
=======

  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      publishableKey: SupabaseConfig.supabasePublishableKey,
    );
  }

>>>>>>> dzaki
  runApp(const AyamGeprekAmbonApp());
}

class AyamGeprekAmbonApp extends StatelessWidget {
  const AyamGeprekAmbonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
<<<<<<< HEAD
      title: 'Geprek Ambon',
=======
      title: 'Ayam Geprek Ambon — Admin',
>>>>>>> dzaki
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
