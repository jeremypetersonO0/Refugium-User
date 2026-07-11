// lib/views/gamification/game_kuis_page.dart
import 'package:flutter/material.dart';

class GameKuisPage extends StatefulWidget {
  final Function(int) onGameSelesai;
  const GameKuisPage({super.key, required this.onGameSelesai});

  @override
  State<GameKuisPage> createState() => _GameKuisPageState();
}

class _GameKuisPageState extends State<GameKuisPage> {
  int _currentQuestionIndex = 0;
  bool _sudahMenjawab = false;
  int? _pilihanIndexTerpilih;

  final List<Map<String, dynamic>> _daftarSoal = [
    {
      'pertanyaan': 'Ada orang tidak dikenal mengirim link lewat DM Instagram dan menyuruhmu mengkliknya untuk mendapat skin game gratis. Tindakanmu?',
      'pilihan': [
        'Langsung klik karena lumayan gratis',
        'Abaikan, blokir, dan laporkan ke orang tua/Refugium',
        'Bagikan link tersebut ke grup kelas'
      ],
      'jawabanBenar': 1,
      'edukasi': 'Keren! Jangan sembarang klik link asing karena bisa jadi itu kedok Phishing (pencurian data).'
    },
    {
      'pertanyaan': 'Teman sekelasmu terus-menerus diejek dan dikirimi kata-kata kasar di grup WhatsApp. Apa yang sebaiknya kamu lakukan?',
      'pilihan': [
        'Ikut mengejek biar seru',
        'Diam saja pura-pura tidak tahu',
        'Membela temanmu dan screenshot buktinya untuk dilaporkan'
      ],
      'jawabanBenar': 2,
      'edukasi': 'Tepat sekali! Menghadapi Cyberbullying butuh keberanian untuk menyimpan bukti dan melapor.'
    }
  ];

  void _pilihJawaban(int index) {
    if (_sudahMenjawab) return;
    setState(() {
      _sudahMenjawab = true;
      _pilihanIndexTerpilih = index;
    });
  }

  void _lanjutSoal() {
    if (_currentQuestionIndex < _daftarSoal.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _sudahMenjawab = false;
        _pilihanIndexTerpilih = null;
      });
    } else {
      // Game selesai
      widget.onGameSelesai(0); // Tidak pakai XP
      _tampilkanDialogSelesai();
    }
  }

  void _tampilkanDialogSelesai() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🎉 Selamat!', style: TextStyle(fontFamily: 'Belanosima')),
        content: const Text(
          'Kamu berhasil menyelesaikan semua misi!',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'AnticDidone'),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // tutup dialog
              Navigator.pop(context); // kembali ke Game Hub
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A5276),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('OK', style: TextStyle(fontFamily: 'Belanosima')),
          ),
        ],
      ),
    );
  }

  // ==================== BUILD ====================
  @override
  Widget build(BuildContext context) {
    final soalAktif = _daftarSoal[_currentQuestionIndex];
    final isLast = _currentQuestionIndex == _daftarSoal.length - 1;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A5276)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Misi Ke-${_currentQuestionIndex + 1}',
          style: const TextStyle(
            color: Color(0xFF1A5276),
            fontFamily: 'Belanosima',
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1A5276)),
            onPressed: () {
              setState(() {
                _currentQuestionIndex = 0;
                _sudahMenjawab = false;
                _pilihanIndexTerpilih = null;
              });
            },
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
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress bar
                LinearProgressIndicator(
                  value: (_currentQuestionIndex + 1) / _daftarSoal.length,
                  backgroundColor: Colors.grey[200],
                  color: const Color(0xFF1A5276),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 8),
                Text(
                  'Soal ${_currentQuestionIndex + 1} dari ${_daftarSoal.length}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF2C3E50),
                    fontFamily: 'AnticDidone',
                  ),
                ),
                const SizedBox(height: 24),

                // Pertanyaan
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Text(
                    soalAktif['pertanyaan'],
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Belanosima',
                      color: Color(0xFF1A5276),
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Pilihan Jawaban
                Expanded(
                  child: ListView.separated(
                    itemCount: soalAktif['pilihan'].length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      Color cardColor = Colors.white;
                      Color borderColor = Colors.grey.withOpacity(0.3);
                      if (_sudahMenjawab) {
                        if (index == soalAktif['jawabanBenar']) {
                          cardColor = Colors.green.withOpacity(0.15);
                          borderColor = Colors.green;
                        } else if (index == _pilihanIndexTerpilih) {
                          cardColor = Colors.red.withOpacity(0.15);
                          borderColor = Colors.red;
                        }
                      } else if (_pilihanIndexTerpilih == index) {
                        borderColor = const Color(0xFF1A5276);
                      }

                      return GestureDetector(
                        onTap: _sudahMenjawab ? null : () => _pilihJawaban(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderColor, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: borderColor == Colors.green
                                      ? Colors.green
                                      : borderColor == Colors.red
                                          ? Colors.red
                                          : const Color(0xFF1A5276).withOpacity(0.1),
                                ),
                                child: Center(
                                  child: Text(
                                    String.fromCharCode(65 + index),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: borderColor == Colors.green || borderColor == Colors.red
                                          ? Colors.white
                                          : const Color(0xFF1A5276),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  soalAktif['pilihan'][index],
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: _sudahMenjawab && index == _pilihanIndexTerpilih && index != soalAktif['jawabanBenar']
                                        ? Colors.red
                                        : Colors.black87,
                                    fontFamily: 'AnticDidone',
                                  ),
                                ),
                              ),
                              if (_sudahMenjawab && index == soalAktif['jawabanBenar'])
                                const Icon(Icons.check_circle, color: Colors.green),
                              if (_sudahMenjawab && index == _pilihanIndexTerpilih && index != soalAktif['jawabanBenar'])
                                const Icon(Icons.cancel, color: Colors.red),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Edukasi & Tombol Lanjut
                if (_sudahMenjawab) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A5276).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _pilihanIndexTerpilih == soalAktif['jawabanBenar']
                              ? Icons.emoji_events
                              : Icons.lightbulb,
                          color: _pilihanIndexTerpilih == soalAktif['jawabanBenar']
                              ? Colors.amber
                              : const Color(0xFF1A5276),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            soalAktif['edukasi'],
                            style: TextStyle(
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                              color: const Color(0xFF1A5276).withOpacity(0.8),
                              fontFamily: 'AnticDidone',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _lanjutSoal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A5276),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 4,
                      ),
                      child: Text(
                        isLast ? 'Selesaikan Misi 🎯' : 'Pertanyaan Berikutnya →',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ] else ...[
                  const Spacer(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}