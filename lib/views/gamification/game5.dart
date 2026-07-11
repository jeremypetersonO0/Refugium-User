// lib/views/gamification/game5.dart
import 'package:flutter/material.dart';
import '../../controllers/game_controller.dart';

class Game5 extends StatefulWidget {
  const Game5({super.key});

  @override
  State<Game5> createState() => _Game5State();
}

class _Game5State extends State<Game5> {
  final GameController _gameController = GameController();
  String? selectedZone;
  final String correctAnswer = "berbahaya";
  bool _isCompleted = false;

  void _resetGame() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Game?'),
        content: const Text('Yakin ingin mereset progress game ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tidak', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _gameController.resetGame('game5');
              setState(() {
                selectedZone = null;
                _isCompleted = false;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Game direset!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Iya, Reset!', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _handleAnswer(String zone) {
    setState(() => selectedZone = zone);
    if (zone == correctAnswer && !_isCompleted) {
      _isCompleted = true;
      _gameController.markGameCompleted('game5');
      _showCompleteDialog();
    }
  }

  void _showCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff8AAEE0), Color(0xffffffff)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified, color: Colors.green, size: 70),
              const SizedBox(height: 16),
              const Text(
                '🎉 Benar!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Belanosima'),
              ),
              const SizedBox(height: 12),
              const Text(
                'Profil seperti itu berbahaya! Jangan pernah taruh nama lengkap, alamat, dan sekolah di profil publik ya!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontFamily: 'AnticDidone'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context); // kembali ke Game Hub
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A5276),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 45),
                ),
                child: const Text('Kembali', style: TextStyle(fontFamily: 'Belanosima')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A5276)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Oversharing Profil',
          style: TextStyle(color: Color(0xFF1A5276), fontFamily: 'Belanosima', fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1A5276)),
            onPressed: _resetGame,
            tooltip: 'Reset Game',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff8AAEE0), Color(0xffffffff)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/game5.png',
                  fit: BoxFit.cover,
                  color: Colors.white.withOpacity(0.3),
                  colorBlendMode: BlendMode.lighten,
                ),
              ),
              Positioned(
                bottom: 220,
                left: screenWidth / 2 - 8 - 140,
                width: 140,
                height: 120,
                child: GestureDetector(
                  onTap: () => _handleAnswer("aman"),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    decoration: BoxDecoration(
                      color: selectedZone == "aman" ? Colors.green.withOpacity(0.2) : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.green.withOpacity(0.6), width: 1.5),
                      boxShadow: [
                        BoxShadow(color: Colors.green.withOpacity(0.2), blurRadius: 10, spreadRadius: 1, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text('✅', style: TextStyle(fontSize: 28)),
                        SizedBox(height: 8),
                        Text('Boleh dishare', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 220,
                left: screenWidth / 2 + 8,
                width: 140,
                height: 120,
                child: GestureDetector(
                  onTap: () => _handleAnswer("berbahaya"),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    decoration: BoxDecoration(
                      color: selectedZone == "berbahaya" ? Colors.red.withOpacity(0.2) : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.red.withOpacity(0.6), width: 1.5),
                      boxShadow: [
                        BoxShadow(color: Colors.red.withOpacity(0.2), blurRadius: 10, spreadRadius: 1, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text('🚫', style: TextStyle(fontSize: 28)),
                        SizedBox(height: 8),
                        Text('Tidak aman,\nterlalu banyak\ninformasi pribadi', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red)),
                      ],
                    ),
                  ),
                ),
              ),
              if (selectedZone != null)
                Positioned(
                  bottom: 60,
                  left: 20,
                  right: 20,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: selectedZone == correctAnswer ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Text(
                      selectedZone == correctAnswer
                          ? '🎉 Benar! Profil seperti itu berbahaya!\nJangan pernah taruh nama lengkap, alamat, dan sekolah di profil publik ya!'
                          : 'Kurang tepat!\nProfilnya mengandung banyak informasi pribadi yang bisa disalahgunakan orang asing.',
                      style: const TextStyle(color: Colors.white, fontFamily: 'AnticDidone'),
                      textAlign: TextAlign.center,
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