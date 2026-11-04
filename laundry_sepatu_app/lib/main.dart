import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constants/app_colors.dart';
import 'views/startup_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Supabase (URL dasar saja tanpa /rest/v1/)
  await Supabase.initialize(
    url: 'https://pvbqnanubxxtordovpvo.supabase.co',
    anonKey: 'sb_publishable_PpGWKCn5n5O4J4DUUDQ9mA_N7G1eq_v',
  );

  runApp(const SoleCareApp());
}

class SoleCareApp extends StatelessWidget {
  const SoleCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoleCare Kas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primaryBlue,
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Roboto',
      ),
      home: const StartupView(),
    );
  }
}