// lib/views/features/chatshield_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../controllers/chatshield_controller.dart';

class ChatShieldPage extends StatefulWidget {
  const ChatShieldPage({super.key});

  @override
  State<ChatShieldPage> createState() => _ChatShieldPageState();
}

class _ChatShieldPageState extends State<ChatShieldPage> {
  final TextEditingController chatController = TextEditingController();
  final ScrollController _historyScrollController = ScrollController();
  final ChatShieldController _chatController = ChatShieldController();

  // ============================================================
  // STATE UNTUK REAL-TIME
  // ============================================================
  String _currentStatus = 'Aman';
  Color _currentStatusColor = Colors.green;
  IconData _currentStatusIcon = Icons.check_circle;
  String _currentDetail = 'Tidak ada kata berbahaya terdeteksi.';
  Timer? _debounceTimer;

  // ============================================================
  // 🔥 ALGORITMA KLASIFIKASI CERDAS (LENGKAP)
  // ============================================================
  Map<String, dynamic> klasifikasiPesanCerdas(String text) {
    final String cleaned = text.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), ' ');
    final List<String> tokens = cleaned.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();

    final Map<String, Map<String, int>> kataKategori = {
      'Bullying': {
        'bodoh': 3,
        'tolol': 3,
        'bego': 3,
        'idiot': 3,
        'goblok': 4,
        'jelek': 2,
        'benci': 3,
        'sampah': 4,
        'pecundang': 3,
        'ga guna': 4,
        'kontol': 5,
        'memek': 5,
        'bajingan': 4,
        'asu': 4,
        'anjing': 3,
        'babi': 3,
      },
      'Pelecehan': {
        'seks': 4,
        'bugil': 5,
        'telanjang': 4,
        'cabul': 5,
        'pelecehan': 4,
        'sentuh': 3,
        'rayu': 3,
        'porno': 5,
        'mesum': 4,
        'nudes': 5,
      },
      'Ancaman': {
        'mati': 5,
        'bunuh': 5,
        'habisi': 5,
        'bacok': 5,
        'tusuk': 5,
        'awas': 3,
        'datang ke rumah': 5,
        'tunggu kamu': 4,
        'kill': 5,
        'bunuh diri': 5,
      },
      'Phishing': {
        'klik link': 5,
        'password': 5,
        'otp': 5,
        'login': 3,
        'verifikasi': 3,
        'hadiah': 2,
        'gratis': 2,
        'voucher': 2,
        'transfer': 4,
        'rekening': 3,
        'klik di sini': 4,
        'www': 4,
        'http': 5,
        'bit.ly': 5,
        'kirim uang': 4,
        'nomor rekening': 4,
      },
    };

    final bool hasUrl = RegExp(r'(https?:\/\/[^\s]+|www\.[^\s]+|bit\.ly\/[^\s]+)')
        .hasMatch(text.toLowerCase());

    Map<String, int> skorKategori = {};
    Map<String, List<String>> kataTemuan = {};

    kataKategori.forEach((kategori, kataMap) {
      int skor = 0;
      List<String> ditemukan = [];

      kataMap.forEach((kata, bobot) {
        bool found;
        if (kata.contains(' ')) {
          found = cleaned.contains(kata);
        } else {
          final regex = RegExp(r'\b' + RegExp.escape(kata) + r'\b');
          found = regex.hasMatch(cleaned);
        }
        if (found) {
          skor += bobot;
          ditemukan.add('"$kata" (+$bobot)');
        }
      });

      if (kategori == 'Phishing' && hasUrl) {
        skor += 5;
        ditemukan.add('🔗 URL terdeteksi (+5)');
      }

      if (skor > 0) {
        skorKategori[kategori] = skor;
        kataTemuan[kategori] = ditemukan;
      }
    });

    if (skorKategori.isEmpty) {
      return {
        'kategori': 'Aman',
        'isBerbahaya': false,
        'skor': 0,
        'pesan':
            '✅ Pesan ini tergolong AMAN.\nTidak terdeteksi kata-kata berbahaya.',
        'rekomendasi': 'Tetap waspada dan jangan bagikan data pribadi.',
        'kataTemuan': [],
        'warna': Colors.green,
        'tingkatRisiko': 'Rendah',
      };
    }

    String kategoriUtama = '';
    int skorTertinggi = 0;
    skorKategori.forEach((kategori, skor) {
      if (skor > skorTertinggi) {
        skorTertinggi = skor;
        kategoriUtama = kategori;
      }
    });

    String tingkatRisiko;
    Color warnaRisiko;
    if (skorTertinggi >= 12) {
      tingkatRisiko = '🔴 TINGGI';
      warnaRisiko = Colors.red;
    } else if (skorTertinggi >= 7) {
      tingkatRisiko = '🟠 SEDANG';
      warnaRisiko = Colors.orange;
    } else {
      tingkatRisiko = '🟡 RENDAH';
      warnaRisiko = Colors.amber;
    }

    Map<String, String> rekomendasi = {
      'Bullying':
          '📌 Jangan balas dengan emosi.\n📌 Simpan screenshot.\n📌 Blokir akun pelaku.\n📌 Laporkan ke guru/orang tua.',
      'Pelecehan':
          '📌 Jangan melanjutkan percakapan.\n📌 Simpan semua bukti.\n📌 Blokir pelaku.\n📌 Laporkan ke Refugium.',
      'Ancaman':
          '📌 Jangan dianggap enteng.\n📌 Simpan semua bukti.\n📌 Segera laporkan ke orang tua/guru.\n📌 Jika darurat, hubungi polisi (110).',
      'Phishing':
          '📌 JANGAN KLIK tautan apapun.\n📌 Jangan berikan OTP/password.\n📌 Laporkan sebagai spam.\n📌 Aktifkan autentikasi dua faktor.',
    };

    String pesanRekomendasi = rekomendasi[kategoriUtama] ??
        '📌 Konsultasikan dengan orang dewasa terpercaya.';

    String pesanOutput =
        '⚠️ Pesan terdeteksi sebagai **$kategoriUtama** (Risiko $tingkatRisiko)\n\n'
        '📝 Kata terdeteksi:\n• ${kataTemuan[kategoriUtama]?.join('\n• ') ?? '-'}\n\n'
        '💡 Rekomendasi:\n$pesanRekomendasi';

    return {
      'kategori': kategoriUtama,
      'isBerbahaya': true,
      'skor': skorTertinggi,
      'pesan': pesanOutput,
      'rekomendasi': pesanRekomendasi,
      'kataTemuan': kataTemuan[kategoriUtama] ?? [],
      'warna': warnaRisiko,
      'tingkatRisiko': tingkatRisiko,
    };
  }

  // ============================================================
  // ANALISIS REAL-TIME
  // ============================================================
  void _analisisRealTime(String text) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (text.trim().isEmpty) {
        setState(() {
          _currentStatus = 'Aman';
          _currentStatusColor = Colors.green;
          _currentStatusIcon = Icons.check_circle;
          _currentDetail = 'Tidak ada kata berbahaya terdeteksi.';
        });
        return;
      }
      final hasil = klasifikasiPesanCerdas(text);
      setState(() {
        if (hasil['isBerbahaya']) {
          _currentStatus = '⚠️ ${hasil['kategori']}';
          _currentStatusColor = hasil['warna'];
          _currentStatusIcon = Icons.warning_amber_rounded;
          _currentDetail = 'Skor: ${hasil['skor']} · ${hasil['tingkatRisiko']}';
        } else {
          _currentStatus = '✅ Aman';
          _currentStatusColor = Colors.green;
          _currentStatusIcon = Icons.check_circle;
          _currentDetail = 'Tidak ada kata berbahaya terdeteksi.';
        }
      });
    });
  }

  // ============================================================
  // TAMPILKAN DIALOG HASIL & SIMPAN KE FIRESTORE
  // ============================================================
  void tampilkanHasilKlasifikasi() async {
    String text = chatController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan pesan terlebih dahulu!')),
      );
      return;
    }

    final hasil = klasifikasiPesanCerdas(text);

    // Simpan ke Firestore via controller
    await _chatController.saveChatHistory(
      inputText: text,
      hasilKlasifikasi: hasil,
    );

    // Tampilkan dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 20,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Colors.grey.shade50],
            ),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: hasil['warna'].withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: hasil['warna'], width: 2),
                ),
                child: Icon(
                  hasil['isBerbahaya'] ? Icons.warning_amber_rounded : Icons.check_circle,
                  color: hasil['warna'],
                  size: 60,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                hasil['isBerbahaya'] ? '⚠️ ${hasil['kategori']}' : '✅ ${hasil['kategori']}',
                style: TextStyle(
                  fontFamily: 'Belanosima',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: hasil['warna'],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F3FA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text(
                  hasil['pesan'],
                  style: const TextStyle(
                    fontFamily: 'AnticDidone',
                    fontSize: 14,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xff8AAEE0),
                        side: const BorderSide(color: Color(0xff8AAEE0)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        minimumSize: const Size(double.infinity, 45),
                      ),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: hasil['pesan']));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Hasil disalin ke clipboard'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('Salin'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff8AAEE0),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        minimumSize: const Size(double.infinity, 45),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'OK',
                        style: TextStyle(fontFamily: 'Belanosima', fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    chatController.clear();
    setState(() {
      _currentStatus = 'Aman';
      _currentStatusColor = Colors.green;
      _currentStatusIcon = Icons.check_circle;
      _currentDetail = 'Tidak ada kata berbahaya terdeteksi.';
    });
  }

  // ============================================================
  // HAPUS RIWAYAT
  // ============================================================
  void _hapusRiwayat(String docId) async {
    await _chatController.deleteHistoryItem(docId);
  }

  // ============================================================
  // BUILD UI
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xff8AAEE0).withOpacity(0.9),
              Colors.white,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // HEADER KEMBALI
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(blurRadius: 8, color: Colors.black12, offset: Offset(0, 2)),
                      ],
                    ),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_back, color: Color(0xff6C8ED9)),
                          SizedBox(width: 5),
                          Text(
                            "Kembali",
                            style: TextStyle(
                              fontFamily: 'Belanosima',
                              fontWeight: FontWeight.bold,
                              color: Color(0xff6C8ED9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // BOX INPUT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  height: 350,
                  decoration: BoxDecoration(
                    color: const Color(0xffD5DEEF),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: const Color(0xffB1C9EF), width: 4),
                    boxShadow: const [
                      BoxShadow(blurRadius: 10, color: Colors.black12, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Ketik chat yang ingin diperiksa",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Belanosima',
                              color: Color(0xff3A5A80),
                            ),
                          ),
                          ValueListenableBuilder<TextEditingValue>(
                            valueListenable: chatController,
                            builder: (context, value, child) {
                              return Text(
                                '${value.text.length}/500',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontFamily: 'AnticDidone',
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Expanded(
                        child: TextField(
                          controller: chatController,
                          maxLines: null,
                          expands: true,
                          maxLength: 500,
                          buildCounter: (
                            BuildContext context, {
                            required int currentLength,
                            required bool isFocused,
                            required int? maxLength,
                          }) =>
                              const SizedBox.shrink(),
                          textAlignVertical: TextAlignVertical.top,
                          onChanged: _analisisRealTime,
                          decoration: InputDecoration(
                            hintText: "Masukkan pesan...",
                            alignLabelWithHint: true,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: const BorderSide(color: Color(0xff8AAEE0), width: 2),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: tampilkanHasilKlasifikasi,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xff8AAEE0), Color(0xff6C8ED9)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.blueGrey,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.send, color: Colors.white),
                                  SizedBox(width: 10),
                                  Text(
                                    "Kirim",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Belanosima',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // STATUS REAL-TIME
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [
                      BoxShadow(blurRadius: 6, color: Colors.black12),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(_currentStatusIcon, color: _currentStatusColor, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _currentStatus,
                          style: TextStyle(
                            fontFamily: 'Belanosima',
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: _currentStatusColor,
                          ),
                        ),
                      ),
                      Text(
                        _currentDetail,
                        style: const TextStyle(
                          fontFamily: 'AnticDidone',
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // ============================================================
              // STREAMBUILDER UNTUK RIWAYAT DARI FIRESTORE
              // ============================================================
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _chatController.getHistoryStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xff8AAEE0),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 60, color: Colors.red.shade300),
                            const SizedBox(height: 16),
                            Text(
                              'Gagal memuat riwayat',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.red.shade400,
                                fontFamily: 'Belanosima',
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final data = snapshot.data?.docs ?? [];

                    if (data.isEmpty) {
                      return const Center(
                        child: Text(
                          'Belum ada riwayat analisis',
                          style: TextStyle(
                            fontFamily: 'AnticDidone',
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: _historyScrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final doc = data[index];
                        final docData = doc.data() as Map<String, dynamic>;

                        // Ambil warna dari field 'warna' (int value)
                        int? colorValue = docData['warna'] as int?;
                        Color itemColor = Colors.green;
                        if (colorValue != null) {
                          itemColor = Color(colorValue);
                        }

                        // Ambil timestamp
                        Timestamp? timestamp = docData['timestamp'] as Timestamp?;
                        String waktu = '';
                        if (timestamp != null) {
                          final date = timestamp.toDate();
                          waktu =
                              '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
                        }

                        return Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: BorderSide(color: itemColor.withOpacity(0.3), width: 1),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: itemColor.withOpacity(0.2),
                              child: Icon(
                                docData['isBerbahaya'] == true ? Icons.warning : Icons.check,
                                color: itemColor,
                                size: 18,
                              ),
                            ),
                            title: Text(
                              docData['kategori'] ?? 'Aman',
                              style: TextStyle(
                                fontFamily: 'Belanosima',
                                fontWeight: FontWeight.bold,
                                color: itemColor,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              docData['inputText'] ?? '',
                              style: const TextStyle(
                                fontFamily: 'AnticDidone',
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  waktu,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                    fontFamily: 'AnticDidone',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                                  onPressed: () => _hapusRiwayat(doc.id),
                                  tooltip: 'Hapus',
                                ),
                              ],
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // MASKOT
              Container(
                height: 120,
                alignment: Alignment.bottomCenter,
                child: Image.asset(
                  "assets/maskot2.png",
                  height: 110,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    chatController.dispose();
    _historyScrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }
}