import 'package:flutter/material.dart';
import 'package:laundry_sepatu_app/views/main_navigation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constants/app_colors.dart';
import 'views/startup_view.dart';
import 'views/login_view.dart'; 


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
      // Memantau status login secara real-time
      home: StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          // Jika sedang proses mengecek sesi awal
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const StartupView();
          }

          final session = snapshot.data?.session ?? Supabase.instance.client.auth.currentSession;

          // Jika user sudah login -> langsung tampilkan Main Navigation / Beranda
          if (session != null) {
            return const MainNavigation(); 
          }
          return const LoginView(); 
        },
      ),
    );
  }
}