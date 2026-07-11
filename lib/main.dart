// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// === IMPOR HALAMAN AUTH ===
import 'views/auth/sign_in_page.dart';
import 'views/auth/sign_up_page.dart';
import 'views/auth/forgot_password_page.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// === IMPOR HALAMAN DASHBOARD ===
import 'views/dashboard/home_page.dart';
import 'views/dashboard/profile_page.dart';
import 'views/dashboard/history_page.dart';
import 'views/dashboard/information_page.dart';

// === IMPOR HALAMAN FEATURES ===
import 'views/features/chatshield_page.dart';
import 'views/features/article_page.dart';
import 'views/features/chat_ai/chat_ai_page.dart';

// === IMPOR HALAMAN GAMIFICATION ===
import 'views/gamification/halaman_depan_game.dart';

// === IMPOR HALAMAN PELAPORAN ===
import 'views/features/pelaporan/form_pelapor_page.dart';
import 'views/features/pelaporan/detail_pelapor_page.dart';
import 'views/features/pelaporan/laporan_berhasil_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Refugium',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1A5276),
        useMaterial3: true,
        fontFamily: 'Belanosima',
      ),
      initialRoute: '/',
      routes: {
        // === AUTH FLOW ===
        '/': (context) => const SignInPage(),
        '/register': (context) => const SignUpPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),

        // === DASHBOARD ===
        '/dashboard': (context) => const HomePage(),
        '/profile': (context) => const ProfilePage(),
        '/history': (context) => const HistoryPage(),
        '/information': (context) => const InformationPage(),

        // === FEATURES ===
        '/chatshield': (context) => const ChatShieldPage(),
        '/artikel': (context) => const HalamanArtikel(),
        '/chat-ai': (context) => const ChatAIPage(),

        // === GAMIFICATION ===
        '/games': (context) => const HalamanDepanGame(),

        // === PELAPORAN ===
        '/laporan/form': (context) => const FormPelaporanPage(),
        '/laporan/detail': (context) => const DetailPelaporanPage(
              nama: '',
              email: '',
              tglLahir: '',
              noTelp: '',
            ),
        '/laporan/berhasil': (context) => const LaporanBerhasilPage(),
      },
    );
  }
}