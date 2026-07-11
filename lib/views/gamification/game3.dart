// lib/views/gamification/game3.dart
import 'package:flutter/material.dart';
import '../../controllers/game_controller.dart';

class Game3 extends StatefulWidget {
  const Game3({super.key});

  @override
  State<Game3> createState() => _Game3State();
}

class _Game3State extends State<Game3> {
  final GameController _gameController = GameController();
  final double startY = 320;
  final double spacing = 60;

  List<Offset> get rightPoints =>
      List.generate(7, (i) => Offset(20 + 190 + 10 + 8, startY + (i * spacing) + 22));

  late final double centerY = startY + (3 * spacing) + 22;
  late final Offset redButtonPos = Offset(300 + 30, centerY - 40 + 30);
  late final Offset greenButtonPos = Offset(300 + 30, centerY + 40 + 30);

  final List<String> questions = [
    'mengejek teman',
    'melaporkan orang yang\nmencurigakan',
    'diam ketika teman dibully',
    'memblokir orang yang\nmengirim pesan tidak pantas',
    'menuruti perintah orang asing',
    'menjaga privasi diri',
    'membully orang lain karena\nseru',
  ];
  final List<bool> correctAnswers = [false, true, false, true, false, true, false];
  final List<String> wrongFeedbacks = [
    'Mengejek teman bisa menyakiti perasaan orang lain.',
    'Melaporkan orang mencurigakan justru tindakan yang benar.',
    'Diam saat bullying membuat masalah makin besar.',
    'Memblokir pesan tidak pantas adalah langkah aman.',
    'Menuruti orang asing sangat berbahaya.',
    'Menjaga privasi diri membantu kita tetap aman.',
    'Membully orang lain bisa melukai perasaan mereka.',
  ];

  int? selectedDotIndex;
  Map<int, bool> connectedAnswers = {};
  bool _isCompleted = false;

  bool get allAnsweredCorrect {
    if (connectedAnswers.length != questions.length) return false;
    for (int i = 0; i < questions.length; i++) {
      if (connectedAnswers[i] != correctAnswers[i]) return false;
    }
    return true;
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
              await _gameController.resetGame('game3');
              setState(() {
                connectedAnswers.clear();
                selectedDotIndex = null;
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

  void _checkCompletion() {
    if (allAnsweredCorrect && !_isCompleted) {
      setState(() => _isCompleted = true);
      _gameController.markGameCompleted('game3');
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
              const Icon(Icons.emoji_events, color: Colors.amber, size: 70),
              const SizedBox(height: 16),
              const Text(
                '🎉 Semua Jawaban Benar!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Belanosima'),
              ),
              const SizedBox(height: 12),
              const Text(
                'Kamu berhasil mencocokkan semua perilaku dengan benar!',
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
          'Match & Mix',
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
                  'assets/game3.png',
                  fit: BoxFit.cover,
                  color: Colors.white.withOpacity(0.3),
                  colorBlendMode: BlendMode.lighten,
                ),
              ),
              Positioned(
                top: 70,
                left: 0,
                right: 0,
                child: Column(
                  children: const [
                    Icon(Icons.sync_alt, color: Color(0xFF9C27B0), size: 22),
                    SizedBox(height: 4),
                    Text(
                      'Match and Mix: Baik atau Buruk?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF9C27B0),
                        fontFamily: 'Belanosima',
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 165,
                left: 24,
                child: Container(
                  width: screenWidth * 0.55,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 6),
                    ],
                  ),
                  child: const Text(
                    'Cocokkan ke pasangan yang tepat yaa!\n'
                    'Tekan titik hitam lalu pilih 🔴 atau 🟢',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF2D5DA8),
                      fontWeight: FontWeight.w600,
                      fontFamily: 'AnticDidone',
                    ),
                  ),
                ),
              ),
              ...List.generate(7, (index) {
                final isSelected = selectedDotIndex == index;
                final isConnected = connectedAnswers.containsKey(index);
                final isCorrect = isConnected && connectedAnswers[index] == correctAnswers[index];
                final isWrong = isConnected && connectedAnswers[index] != correctAnswers[index];
                return Positioned(
                  top: startY + index * spacing,
                  left: 20,
                  child: Row(
                    children: [
                      Container(
                        width: 190,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isWrong ? Colors.red.shade100 : isCorrect ? Colors.green.shade100 : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isWrong ? Colors.red : isCorrect ? Colors.green : isSelected ? Colors.blue : Colors.grey.shade300,
                            width: isSelected || isWrong || isCorrect ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          questions[index],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11, fontFamily: 'AnticDidone'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => setState(() => selectedDotIndex = index),
                        child: Container(
                          width: isSelected ? 20 : 16,
                          height: isSelected ? 20 : 16,
                          decoration: BoxDecoration(
                            color: isConnected ? (connectedAnswers[index]! ? Colors.green : Colors.red) : (isSelected ? Colors.blue : Colors.black),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              Positioned(
                left: 300,
                top: centerY - 40,
                child: _colorButton(false),
              ),
              Positioned(
                left: 300,
                top: centerY + 40,
                child: _colorButton(true),
              ),
              ...connectedAnswers.entries.map((e) {
                final end = e.value ? greenButtonPos : redButtonPos;
                return IgnorePointer(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: LinePainter(
                      start: rightPoints[e.key],
                      end: end,
                      color: e.value ? Colors.green : Colors.red,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _colorButton(bool isGreen) {
    return GestureDetector(
      onTap: () => _handleSelect(isGreen),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: isGreen ? Colors.green : Colors.red,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isGreen ? Icons.check : Icons.close,
          color: Colors.white,
        ),
      ),
    );
  }

  void _handleSelect(bool isGreen) {
    if (selectedDotIndex == null) return;
    final index = selectedDotIndex!;
    setState(() {
      connectedAnswers[index] = isGreen;
      selectedDotIndex = null;
    });
    if (isGreen != correctAnswers[index]) {
      Future.delayed(const Duration(milliseconds: 200), () {
        _showWrongDialog(index);
      });
    } else {
      _checkCompletion();
    }
  }

  void _showWrongDialog(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Kurang tepat!'),
        content: Text(wrongFeedbacks[index]),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => connectedAnswers.remove(index));
            },
            child: const Text('Coba Lagi'),
          )
        ],
      ),
    );
  }
}

class LinePainter extends CustomPainter {
  final Offset start, end;
  final Color color;
  LinePainter({required this.start, required this.end, required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo((start.dx + end.dx) / 2, start.dy, end.dx, end.dy);
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}