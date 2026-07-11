// lib/views/gamification/game2.dart
import 'package:flutter/material.dart';
import '../../controllers/game_controller.dart';

class Game2 extends StatefulWidget {
  const Game2({super.key});

  @override
  State<Game2> createState() => _Game2State();
}

class _Game2State extends State<Game2> {
  final GameController _gameController = GameController();
  int? _selectedIndex;
  bool _hasAnswered = false;
  final int _correctIndex = 1;
  final List<String> _answers = [
    '🎁   klik linknya, siapa tau beneran',
    '❌   hapus pesan & jangan diklik',
    '🔗   share ke teman-teman',
  ];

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
              await _gameController.resetGame('game2');
              setState(() {
                _selectedIndex = null;
                _hasAnswered = false;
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

  void _handleAnswer(int index) {
    if (_hasAnswered) return;
    setState(() {
      _selectedIndex = index;
      _hasAnswered = true;
    });
    if (index == _correctIndex) {
      _gameController.markGameCompleted('game2');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A5276)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Deteksi Phishing',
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
                  'assets/game2.png',
                  fit: BoxFit.cover,
                  color: Colors.white.withOpacity(0.3),
                  colorBlendMode: BlendMode.lighten,
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.55,
                left: 30,
                right: 30,
                child: Column(
                  children: List.generate(
                    _answers.length,
                    (index) => _buildAnswerButton(index),
                  ),
                ),
              ),
              if (_hasAnswered)
                Positioned(
                  bottom: 60,
                  left: 20,
                  right: 20,
                  child: _buildFeedback(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerButton(int index) {
    bool isSelected = _selectedIndex == index;
    Color bgColor = Colors.white;
    if (_hasAnswered) {
      if (index == _correctIndex) bgColor = Colors.green;
      else if (isSelected) bgColor = Colors.red;
      else bgColor = Colors.grey.shade200;
    }
    return GestureDetector(
      onTap: _hasAnswered ? null : () => _handleAnswer(index),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _hasAnswered ? (index == _correctIndex ? Colors.green : Colors.red) : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            _answers[index],
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _hasAnswered ? Colors.white : Colors.black,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              fontFamily: 'AnticDidone',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedback() {
    bool isCorrect = _selectedIndex == _correctIndex;
    String message = isCorrect
        ? '✅ Jawaban benar! Hapus pesan dan jangan diklik yaa.'
        : '❌ Salah! Link mencurigakan bisa berbahaya.';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCorrect ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }
}