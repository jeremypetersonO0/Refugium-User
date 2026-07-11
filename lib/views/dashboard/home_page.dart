// lib/views/dashboard/home_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../../controllers/profile_controller.dart';
import 'profile_page.dart';

// === IMPOR HALAMAN YANG SUDAH JADI ===
import '../features/article_page.dart';          // Halaman Artikel
import '../features/chatshield_page.dart';      // Halaman Chat Shield
import '../gamification/halaman_depan_game.dart'; // Halaman Game Hub
import '../features/pelaporan/form_pelapor_page.dart'; // Form Pelaporan
import '../dashboard/history_page.dart';        // Riwayat Laporan
import '../dashboard/information_page.dart';     // Tentang Aplikasi



class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProfileController _profileController = ProfileController();
  Timer? _timer;
  int _refreshKey = 0;
  final double _aiButtonSize = 80;

  @override
  void initState() {
    super.initState();
     _profileController.loadProfile();
    _timer = Timer.periodic(const Duration(seconds: 60), (timer) {
      setState(() => _refreshKey++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _greeting(DateTime now) {
    final hour = now.hour;
    if (hour >= 5 && hour < 11) return "selamat pagi\nsemangat menjalani hari!";
    if (hour >= 11 && hour < 15) return "selamat siang\njangan lupa istirahat sejenak";
    if (hour >= 15 && hour < 18) return "selamat sore\nsaatnya bersantai sebentar";
    return "selamat malam\njangan lupa beristirahat";
  }

  String _getBannerImage(DateTime now) {
    final hour = now.hour;
    if (hour >= 5 && hour < 11) return "assets/morning.png";
    if (hour >= 11 && hour < 15) return "assets/afternoon.png";
    if (hour >= 15 && hour < 18) return "assets/evening.png";
    return "assets/night.png";
  }

  String _calculateAge(String? birthDateStr) {
    if (birthDateStr == null || birthDateStr.isEmpty) return "?";
    DateTime? birthDate;
    try {
      birthDate = DateTime.parse(birthDateStr);
    } catch (_) {
      try {
        final parts = birthDateStr.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          birthDate = DateTime(year, month, day);
        }
      } catch (_) {}
    }
    if (birthDate == null) return "?";
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age.toString();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greetingText = _greeting(now);
    final bannerImage = _getBannerImage(now);

    return Scaffold(
      endDrawer: const MyDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff8AAEE0), Color(0xffffffff)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                /// HEADER
                ValueListenableBuilder<ProfileData>(
                  valueListenable: _profileController.profileNotifier,
                  builder: (context, data, _) {
                    final nama = data.nama.isEmpty
                        ? "Hey, Jangan Lupa Update \n Biodata Ya!"
                        : data.nama;
                    final gender = data.jenisKelamin.isEmpty ? "-" : data.jenisKelamin;
                    final age = _calculateAge(data.tanggalLahir);
                    return Container(
                      margin: const EdgeInsets.all(20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6)),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 45,
                            backgroundColor: Colors.grey.shade200,
                            backgroundImage: data.fotoUrl.isNotEmpty
                                ? NetworkImage(data.fotoUrl)
                                : null,
                            child: data.fotoUrl.isEmpty
                                ? const Icon(Icons.person, size: 45, color: Colors.grey)
                                : null,
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                    fontFamily: 'Belanosima',
                                    color: Color(0xFF1A5276),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "$gender | $age tahun",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'AnticDidone',
                                    color: Color(0xFF2C3E50),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                /// BANNER
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(16),
                  height: 110,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xffE8F0FE), Color(0xffD4E2F7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(2, 4)),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          greetingText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontFamily: 'AnticDidone',
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A5276),
                          ),
                        ),
                      ),
                      Image.asset(
                        bannerImage,
                        width: 120,
                        height: 100,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Image.asset(
                          "assets/turu.png",
                          width: 120,
                          height: 100,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                /// LOGO
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset("assets/logo_refugium.png", width: 60),
                    const SizedBox(width: 12),
                    const Text(
                      "refugium",
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'AnticDidone',
                        color: Color(0xFF1A5276),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 30),

                /// GRID MENU (SUDAH BISA NAVIGASI)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 30,
                    mainAxisSpacing: 30,
                    childAspectRatio: 1.1,
                    children: [
                      MenuBox(
                        title: "games",
                        image: "assets/games.png",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HalamanDepanGame(),
                            ),
                          );
                        },
                      ),
                      MenuBox(
                        title: "chatshield",
                        image: "assets/kamera.png",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ChatShieldPage(),
                            ),
                          );
                        },
                      ),
                      MenuBox(
                        title: "artikel",
                        image: "assets/artikel.png",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HalamanArtikel(),
                            ),
                          );
                        },
                      ),
                      MenuBox(
                        title: "lapor!!!",
                        image: "assets/lapor.png",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FormPelaporanPage(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),

      /// NAVBAR
      bottomNavigationBar: Container(
        height: 80,
        color: const Color(0xffcdd8ea),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                GestureDetector(
                  onTap: () {},
                  child: Image.asset("assets/Home.png", width: 60, height: 60),
                ),
                const SizedBox(width: 60),
                Builder(
                  builder: (context) => GestureDetector(
                    onTap: () => Scaffold.of(context).openEndDrawer(),
                    child: Image.asset("assets/Drawer.png", width: 60, height: 60),
                  ),
                ),
              ],
            ),
            Positioned(
              top: -10,
              child: GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/chat-ai');
                },
                child: Container(
                  width: _aiButtonSize,
                  height: _aiButtonSize,
                  decoration: const BoxDecoration(
                    color: Color(0xff8AAEE0),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      "assets/AI.png",
                      width: _aiButtonSize * 0.6,
                      height: _aiButtonSize * 0.6,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// MENU BOX
class MenuBox extends StatelessWidget {
  final String title;
  final String image;
  final VoidCallback? onTap;
  const MenuBox({
    super.key,
    required this.title,
    required this.image,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xffe6eef8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue, width: 2),
          boxShadow: const [
            BoxShadow(blurRadius: 6, color: Colors.black26, offset: Offset(2, 4)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(image, width: 90, height: 90),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontFamily: 'AnticDidone',
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A5276),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// DRAWER
class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          width: 280,
          decoration: BoxDecoration(
            color: const Color(0xffD5DEEF),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              bottomLeft: Radius.circular(20),
            ),
            border: Border.all(color: const Color(0xffB1C9EF), width: 10),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                // My Profile
                drawerItemImage(
                  "assets/profile_kecil.png",
                  "My Profile",
                  () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfilePage(),
                      ),
                    );
                  },
                ),
                customDivider(),
                // Tentang Aplikasi
                drawerItemImage(
                  "assets/information.png",
                  "Tentang Aplikasi",
                  () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const InformationPage(),
                      ),
                    );
                  },
                ),
                customDivider(),
                // Riwayat Laporan
                drawerItemImage(
                  "assets/history.png",
                  "Riwayat Laporan",
                  () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoryPage(),
                      ),
                    );
                  },
                ),
                customDivider(),
                // Logout
                drawerItemImage("assets/logout.png", "Keluar", () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      backgroundColor: Colors.white,
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Apakah Kamu Yakin\nIngin Keluar?",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: 'Belanosima',
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.keyboard_return),
                                label: const Text("Kembali"),
                              ),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    '/',
                                    (route) => false,
                                  );
                                },
                                icon: const Icon(Icons.exit_to_app),
                                label: const Text("Keluar"),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                }),
                customDivider(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget drawerItemImage(String image, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Row(
          children: [
            Image.asset(image, width: 30, height: 30),
            const SizedBox(width: 15),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Belanosima',
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget customDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: const Color(0xffB1C9EF),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}