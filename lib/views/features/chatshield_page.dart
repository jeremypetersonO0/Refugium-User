// lib/views/features/chatshield_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';

class ChatShieldPage extends StatefulWidget {
  const ChatShieldPage({super.key});

  @override
  State<ChatShieldPage> createState() => _ChatShieldPageState();
}

class _ChatShieldPageState extends State<ChatShieldPage> {
  final TextEditingController chatController = TextEditingController();
  final ScrollController _historyScrollController = ScrollController();

  // ============================================================
  // STATE UNTUK REAL-TIME & RIWAYAT
  // ============================================================
  String _currentStatus = 'Aman';
  Color _currentStatusColor = Colors.green;
  IconData _currentStatusIcon = Icons.check_circle;
  String _currentDetail = 'Tidak ada kata berbahaya terdeteksi.';
  final List<Map<String, dynamic>> _history = [];
  Timer? _debounceTimer;

  // ============================================================
  // 🔥 ALGORITMA KLASIFIKASI CERDAS (DITINGKATKAN)
  // ============================================================
  Map<String, dynamic> klasifikasiPesanCerdas(String text) {
    // Preprocessing: lowercasing dan hapus tanda baca (kecuali spasi)
    final String cleaned = text.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), ' ');
    final List<String> tokens = cleaned.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();

    // Database kata-kata berbahaya per kategori (dengan bobot)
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
        'stupid': 3,
        'dumb': 2,
        'loser': 3,
        'jelek banget': 4,
        'tolol banget': 4,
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
        'sex': 4,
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
        'death': 4,
        'bunuh diri': 5,
        'aku bunuh': 5,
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
        'https': 5,
        'bit.ly': 5,
        'kirim uang': 4,
        'nomor rekening': 4,
      },
    };

    // Deteksi URL secara terpisah (tambahan)
    final bool hasUrl = RegExp(r'(https?:\/\/[^\s]+|www\.[^\s]+|bit\.ly\/[^\s]+)')
        .hasMatch(text.toLowerCase());

    // Hitung skor per kategori dengan mencocokkan kata utuh (word boundary)
    Map<String, int> skorKategori = {};
    Map<String, List<String>> kataTemuan = {};

    kataKategori.forEach((kategori, kataMap) {
      int skor = 0;
      List<String> ditemukan = [];

      kataMap.forEach((kata, bobot) {
        // Untuk kata yang mengandung spasi, gunakan contains biasa (frasa)
        // Untuk kata tunggal, gunakan regex word boundary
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

      // Tambahan skor jika ada URL (untuk phishing)
      if (kategori == 'Phishing' && hasUrl) {
        skor += 5;
        ditemukan.add('🔗 URL terdeteksi (+5)');
      }

      if (skor > 0) {
        skorKategori[kategori] = skor;
        kataTemuan[kategori] = ditemukan;
      }
    });

    // Jika tidak ada kata berbahaya
    if (skorKategori.isEmpty) {
      return {
        'kategori': 'Aman',
        'isBerbahaya': false,
        'skor': 0,
        'pesan':
            '✅ Pesan ini tergolong AMAN.\nTidak terdeteksi kata-kata yang mengindikasikan bullying, pelecehan, ancaman, atau phishing.',
        'rekomendasi': 'Tetap waspada dan jangan bagikan data pribadi ke orang asing.',
        'kataTemuan': [],
        'warna': Colors.green,
      };
    }

    // Cari kategori dengan skor tertinggi
    String kategoriUtama = '';
    int skorTertinggi = 0;
    skorKategori.forEach((kategori, skor) {
      if (skor > skorTertinggi) {
        skorTertinggi = skor;
        kategoriUtama = kategori;
      }
    });

    // Tentukan tingkat risiko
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

    // Rekomendasi berdasarkan kategori
    Map<String, String> rekomendasi = {
      'Bullying':
          '📌 Jangan balas dengan emosi.\n📌 Simpan screenshot sebagai bukti.\n📌 Blokir akun pelaku.\n📌 Laporkan ke platform atau guru/orang tua.',
      'Pelecehan':
          '📌 Jangan melanjutkan percakapan.\n📌 Simpan semua bukti.\n📌 Blokir pelaku.\n📌 Laporkan ke Refugium atau pihak berwenang.',
      'Ancaman':
          '📌 Jangan dianggap enteng.\n📌 Simpan semua bukti.\n📌 Segera laporkan ke orang tua/guru.\n📌 Jika darurat, hubungi polisi (110).',
      'Phishing':
          '📌 JANGAN KLIK tautan apapun.\n📌 Jangan berikan OTP/password.\n📌 Laporkan sebagai spam.\n📌 Aktifkan autentikasi dua faktor.',
    };

    String pesanRekomendasi = rekomendasi[kategoriUtama] ??
        '📌 Konsultasikan dengan orang dewasa terpercaya.\n📌 Jangan ragu untuk meminta bantuan.';

    // Buat pesan output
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
  // FUNGSI UNTUK ANALISIS REAL-TIME (DENGAN DEBOUNCE)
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
  // TAMPILKAN DIALOG HASIL (DENGAN ANIMASI & TOMBOL SALIN)
  // ============================================================
  void tampilkanHasilKlasifikasi() {
    String text = chatController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan pesan terlebih dahulu!')),
      );
      return;
    }

    final hasil = klasifikasiPesanCerdas(text);

    // Tambahkan ke riwayat
    setState(() {
      _history.insert(0, {
        'teks': text.length > 30 ? text.substring(0, 30) + '...' : text,
        'kategori': hasil['kategori'],
        'warna': hasil['warna'],
        'waktu': DateTime.now(),
        'detail': hasil,
      });
      if (_history.length > 5) _history.removeLast();
    });

    // Tampilkan dialog dengan animasi
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        elevation: 20,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.grey.shade50,
              ],
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon dengan background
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

              // Kategori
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

              // Detail pesan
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

              // Tombol aksi (Salin & OK)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xff8AAEE0),
                        side: const BorderSide(color: Color(0xff8AAEE0)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        minimumSize: const Size(double.infinity, 45),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          fontFamily: 'Belanosima',
                          fontSize: 16,
                        ),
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

    // Kosongkan input setelah submit
    chatController.clear();
    // Reset status real-time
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
  void _hapusRiwayat(int index) {
    setState(() {
      _history.removeAt(index);
    });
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
              // HEADER KEMBALI (tetap)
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

              // BOX INPUT (tetap dengan height 420, namun ditambah indikator dan counter)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  height: 420,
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
                          // Karakter counter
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

                      // TEXTFIELD
                      Expanded(
                        child: TextField(
                          controller: chatController,
                          maxLines: null,
                          expands: true,
                          maxLength: 500,
                          // Perbaikan: menggunakan SizedBox.shrink() agar tidak error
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

                      // TOMBOL KIRIM (tetap)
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

              // ============================================================
              // BARU: STATUS REAL-TIME & RIWAYAT
              // ============================================================
              Expanded(
                child: Column(
                  children: [
                    // Status real-time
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

                    // Riwayat analisis (list)
                    if (_history.isNotEmpty)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ListView.builder(
                            controller: _historyScrollController,
                            itemCount: _history.length,
                            itemBuilder: (context, index) {
                              final item = _history[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    side: BorderSide(color: item['warna']!.withOpacity(0.3), width: 1),
                                  ),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: item['warna']!.withOpacity(0.2),
                                      child: Icon(
                                        item['kategori'] == 'Aman' ? Icons.check : Icons.warning,
                                        color: item['warna'],
                                        size: 18,
                                      ),
                                    ),
                                    title: Text(
                                      item['kategori'],
                                      style: TextStyle(
                                        fontFamily: 'Belanosima',
                                        fontWeight: FontWeight.bold,
                                        color: item['warna'],
                                        fontSize: 14,
                                      ),
                                    ),
                                    subtitle: Text(
                                      item['teks'],
                                      style: const TextStyle(
                                        fontFamily: 'AnticDidone',
                                        fontSize: 12,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                                      onPressed: () => _hapusRiwayat(index),
                                      tooltip: 'Hapus',
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      )
                    else
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Belum ada riwayat analisis',
                            style: TextStyle(
                              fontFamily: 'AnticDidone',
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // MASKOT (tetap, dengan ukuran lebih kecil agar muat)
              Container(
                height: 160,
                alignment: Alignment.bottomCenter,
                child: Image.asset(
                  "assets/maskot2.png",
                  height: 150,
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