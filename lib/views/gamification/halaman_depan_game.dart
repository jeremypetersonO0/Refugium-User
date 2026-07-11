// lib/views/gamification/halaman_depan_game.dart
import 'package:flutter/material.dart';
import '../../controllers/game_controller.dart';
import '../dashboard/home_page.dart';
import 'game1.dart';
import 'game2.dart';
import 'game3.dart';
import 'game4.dart';
import 'game5.dart';
import 'game_kuis_page.dart';

class HalamanDepanGame extends StatefulWidget {
  const HalamanDepanGame({super.key});

  @override
  State<HalamanDepanGame> createState() => _HalamanDepanGameState();
}

class _HalamanDepanGameState extends State<HalamanDepanGame> {
  final GameController _gameController = GameController();
  Set<String> _completedGames = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    setState(() => _isLoading = true);
    final data = await _gameController.loadCompletedGames();
    setState(() {
      _completedGames = data;
      _isLoading = false;
    });
  }

  void _markGameCompleted(String gameId) async {
    await _gameController.markGameCompleted(gameId);
    // Setelah mark, langsung reload
    _loadProgress();
  }

  void _resetAllGames() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Semua Game?'),
        content: const Text('Semua progress game akan dihapus permanen. Yakin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tidak', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _gameController.resetAllGames();
              _loadProgress();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Semua game direset!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Iya, Reset!', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _navigateToGame(Widget game, String gameId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => game,
      ),
    ).then((_) {
      // Ketika kembali dari game, refresh progres
      _loadProgress();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Edukasi', style: TextStyle(fontFamily: 'Belanosima')),
        backgroundColor: const Color(0xFF1A5276),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomePage()),
              );
            },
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
          child: Column(
            children: [
              // Header Info
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '🎮 Progress Game',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        fontFamily: 'Belanosima',
                        color: Color(0xFF1A5276),
                      ),
                    ),
                    Row(
                      children: [
                        if (_isLoading)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Text(
                            '${_completedGames.length} / 6',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A5276),
                              fontFamily: 'Belanosima',
                            ),
                          ),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: const Icon(Icons.refresh, size: 20, color: Color(0xFF1A5276)),
                          onPressed: _loadProgress,
                          tooltip: 'Refresh progres',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // List Game
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      _buildGameCard(
                        id: 'kuis',
                        title: 'Detektif Cyber Shield',
                        subtitle: 'Uji kemampuanmu mendeteksi bahaya link palsu & cyberbullying!',
                        icon: Icons.gavel,
                        color: Colors.orange,
                        onTap: () => _navigateToGame(
                          GameKuisPage(
                            onGameSelesai: (_) => _markGameCompleted('kuis'),
                          ),
                          'kuis',
                        ),
                      ),
                      _buildGameCard(
                        id: 'game1',
                        title: 'Kuis Data Pribadi',
                        subtitle: 'Pilih tindakan tepat saat ada yang meminta data pribadi.',
                        icon: Icons.shield,
                        color: Colors.blue,
                        onTap: () => _navigateToGame(const Game1(), 'game1'),
                      ),
                      _buildGameCard(
                        id: 'game2',
                        title: 'Deteksi Phishing',
                        subtitle: 'Kenali ciri-ciri link berbahaya.',
                        icon: Icons.warning,
                        color: Colors.red,
                        onTap: () => _navigateToGame(const Game2(), 'game2'),
                      ),
                      _buildGameCard(
                        id: 'game3',
                        title: 'Match & Mix Baik/Buruk',
                        subtitle: 'Cocokkan perilaku ke kategori yang tepat.',
                        icon: Icons.sync_alt,
                        color: Colors.purple,
                        onTap: () => _navigateToGame(const Game3(), 'game3'),
                      ),
                      _buildGameCard(
                        id: 'game4',
                        title: 'Sentuhan Aman',
                        subtitle: 'Seret kartu ke zona aman atau tidak aman.',
                        icon: Icons.handshake,
                        color: Colors.green,
                        onTap: () => _navigateToGame(const Game4(), 'game4'),
                      ),
                      _buildGameCard(
                        id: 'game5',
                        title: 'Oversharing Profil',
                        subtitle: 'Tentukan apakah profil ini aman dibagikan.',
                        icon: Icons.person_off,
                        color: Colors.deepPurple,
                        onTap: () => _navigateToGame(const Game5(), 'game5'),
                      ),
                      const SizedBox(height: 30),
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

  Widget _buildGameCard({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isCompleted = _completedGames.contains(id);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 4,
      shadowColor: Colors.black12,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 30,
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            fontFamily: 'Belanosima',
            color: Color(0xFF1A5276),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 13, fontFamily: 'AnticDidone'),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isCompleted)
              const Icon(Icons.check_circle, color: Colors.green, size: 24),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}