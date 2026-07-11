// lib/views/gamification/game1.dart
import 'package:flutter/material.dart';
import '../../controllers/game_controller.dart';

class Game1 extends StatefulWidget {
  const Game1({super.key});

  @override
  State<Game1> createState() => _Game1State();
}

class _Game1State extends State<Game1> {
  final GameController _gameController = GameController();
  int? _selectedAnswer;
  bool _hasAnswered = false;
  final int _correctAnswer = 2;
  final List<String> _answers = [
    'kasih nomor hp saja',
    'jawab saja, tidak apa - apa',
    'abaikan & cerita ke orang tua',
    'kirim foto dulu',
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
              await _gameController.resetGame('game1');
              setState(() {
                _selectedAnswer = null;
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
      _selectedAnswer = index;
      _hasAnswered = true;
    });
    if (index == _correctAnswer) {
      _gameController.markGameCompleted('game1');
    }
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _showResultDialog(index == _correctAnswer);
    });
  }

  void _showResultDialog(bool isCorrect) {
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
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                color: isCorrect ? Colors.green : Colors.red,
                size: 70,
              ),
              const SizedBox(height: 16),
              Text(
                isCorrect ? '🎉 Jawaban Benar!' : '😅 Jawaban Kurang Tepat',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isCorrect ? Colors.green : Colors.red,
                  fontFamily: 'Belanosima',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isCorrect
                    ? 'Kamu pintar! Jangan pernah beri data pribadi ke orang asing ya.'
                    : 'Yah, kurang tepat. Sebaiknya abaikan dan ceritakan ke orang tua.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, fontFamily: 'AnticDidone'),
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A5276)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Kuis Data Pribadi',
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
                  'assets/game1.png',
                  fit: BoxFit.cover,
                  color: Colors.white.withOpacity(0.3),
                  colorBlendMode: BlendMode.lighten,
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.55,
                left: 30,
                right: 30,
                bottom: 30,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    _answers.length,
                    (index) => _buildAnswerButton(index),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerButton(int index) {
    Color bgColor = Colors.white;
    Color textColor = const Color(0xFF1A5276);
    IconData? icon;
    if (_hasAnswered) {
      if (index == _selectedAnswer) {
        if (index == _correctAnswer) {
          bgColor = Colors.green;
          textColor = Colors.white;
          icon = Icons.check_circle;
        } else {
          bgColor = Colors.red;
          textColor = Colors.white;
          icon = Icons.cancel;
        }
      } else {
        bgColor = Colors.grey.shade200;
        textColor = Colors.grey.shade600;
      }
    }
    return GestureDetector(
      onTap: _hasAnswered ? null : () => _handleAnswer(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 55,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hasAnswered
                ? (index == _selectedAnswer
                    ? (index == _correctAnswer ? Colors.green : Colors.red)
                    : Colors.grey.shade300)
                : Colors.grey.shade300,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Center(
                child: Text(
                  _answers[index],
                  style: TextStyle(
                    fontSize: 15,
                    color: textColor,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'AnticDidone',
                  ),
                ),
              ),
            ),
            if (icon != null)
              Padding(
                padding: const EdgeInsets.only(right: 20),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
          ],
        ),
      ),
    );
  }
}