// lib/views/gamification/game4.dart
import 'package:flutter/material.dart';
import '../../controllers/game_controller.dart';

class Game4 extends StatefulWidget {
  const Game4({super.key});

  @override
  State<Game4> createState() => _Game4State();
}

class _Game4State extends State<Game4> {
  final GameController _gameController = GameController();
  Offset position = Offset.zero;
  String? feedbackText;
  Color? feedbackColor;
  final String correctAnswer = "aman";
  static const double zoneWidth = 120.0;
  static const double zoneHeight = 100.0;
  static const double cardWidth = 160.0;
  static const double zoneGap = 30.0;
  bool _isCompleted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screenWidth = MediaQuery.of(context).size.width;
    position = Offset(screenWidth / 2 - cardWidth / 2, 300);
  }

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
              await _gameController.resetGame('game4');
              setState(() {
                feedbackText = null;
                feedbackColor = null;
                _isCompleted = false;
                final screenWidth = MediaQuery.of(context).size.width;
                position = Offset(screenWidth / 2 - cardWidth / 2, 300);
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

  void checkAnswer(String zone) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final zoneTop = screenHeight * 0.62;

    setState(() {
      if (zone == "aman") {
        final zoneLeft = screenWidth / 2 - zoneGap / 2 - zoneWidth;
        final zoneCenterX = zoneLeft + zoneWidth / 2;
        position = Offset(zoneCenterX - cardWidth / 2, zoneTop - 10);
      } else {
        final zoneLeft = screenWidth / 2 + zoneGap / 2;
        final zoneCenterX = zoneLeft + zoneWidth / 2;
        position = Offset(zoneCenterX - cardWidth / 2, zoneTop - 10);
      }
      if (zone == correctAnswer) {
        feedbackText = 'Benar! Sentuhan Aman\nDokter boleh memeriksa tubuhmu saat sakit, apalagi ada orang tua bersamamu 😊';
        feedbackColor = Colors.green;
        if (!_isCompleted) {
          _isCompleted = true;
          _gameController.markGameCompleted('game4');
          _showCompleteDialog();
        }
      } else {
        feedbackText = 'Kurang tepat!\nCoba perhatikan lagi ya!';
        feedbackColor = Colors.red;
      }
    });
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
              const Icon(Icons.handshake, color: Colors.green, size: 70),
              const SizedBox(height: 16),
              const Text(
                '🎉 Benar!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Belanosima'),
              ),
              const SizedBox(height: 12),
              const Text(
                'Kamu berhasil mengidentifikasi sentuhan yang aman!',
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
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A5276)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Sentuhan Aman',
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
                  'assets/game4.png',
                  fit: BoxFit.cover,
                  color: Colors.white.withOpacity(0.3),
                  colorBlendMode: BlendMode.lighten,
                ),
              ),
              Positioned(
                top: screenHeight * 0.62,
                left: screenWidth / 2 - zoneGap / 2 - zoneWidth,
                width: zoneWidth,
                height: zoneHeight,
                child: DragTarget<String>(
                  onAcceptWithDetails: (data) => checkAnswer("aman"),
                  builder: (context, candidateData, rejectedData) {
                    return Container(
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 117, 220, 120).withOpacity(candidateData.isNotEmpty ? 0.35 : 0.25),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color.fromARGB(255, 76, 175, 80), width: 3),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text('AMAN', style: TextStyle(fontWeight: FontWeight.bold, color: Color.fromARGB(255, 76, 175, 80), fontSize: 13)),
                          SizedBox(height: 4),
                          Text('Seret kesini\nkalau aman', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Color.fromARGB(255, 76, 176, 80))),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: screenHeight * 0.62,
                left: screenWidth / 2 + zoneGap / 2,
                width: zoneWidth,
                height: zoneHeight,
                child: DragTarget<String>(
                  onAcceptWithDetails: (data) => checkAnswer("tidak"),
                  builder: (context, candidateData, rejectedData) {
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(candidateData.isNotEmpty ? 0.35 : 0.25),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.red, width: 3),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text('TIDAK AMAN', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 13)),
                          SizedBox(height: 4),
                          Text('Seret kesini\nkalau tidak aman', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.red)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                left: position.dx,
                top: position.dy,
                child: Draggable<String>(
                  data: "card",
                  feedback: Image.asset('assets/kartu_dokter.png', width: cardWidth),
                  childWhenDragging: const SizedBox(),
                  child: Image.asset('assets/kartu_dokter.png', width: cardWidth * 1.5),
                ),
              ),
              if (feedbackText != null)
                Positioned(
                  top: screenHeight * 0.62 + zoneHeight + 43,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: feedbackColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
                    ),
                    child: Text(
                      feedbackText!,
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