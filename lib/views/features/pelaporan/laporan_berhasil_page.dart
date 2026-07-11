// lib/views/features/pelaporan/laporan_berhasil.dart
import 'package:flutter/material.dart';
import '../../dashboard/home_page.dart';

class LaporanBerhasilPage extends StatelessWidget {
  const LaporanBerhasilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF0F3FA), Color(0xFFB1C9EF)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Image.asset("assets/background_lapor.png", fit: BoxFit.contain),
              ),
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 30),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 15)],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                        child: const Icon(Icons.check, color: Colors.white, size: 28),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        "Laporan kamu\nsudah diterima",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Belanosima',
                        ),
                      ),
                      const SizedBox(height: 15),
                      Image.asset("assets/maskot2.png", height: 160),
                      const SizedBox(height: 10),
                      const Text(
                        "Terima kasih sudah berani berbagi.\n"
                        "Laporanmu akan diteruskan kepada tim yang dapat membantu.\n"
                        "Kamu tidak sendirian, dan ada orang yang peduli dengan keselamatanmu.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: 'Belanosima',
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFA3B0D8),
                        ),
                      ),
                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const HomePage()),
                            (route) => false,
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFF5F9AEC),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Center(
                            child: Text(
                              "Kembali ke Home",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Belanosima',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}