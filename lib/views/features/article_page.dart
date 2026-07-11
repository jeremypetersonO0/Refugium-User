// lib/views/features/artikel_page.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HalamanArtikel extends StatefulWidget {
  const HalamanArtikel({super.key});

  @override
  State<HalamanArtikel> createState() => _HalamanArtikelState();
}

class _HalamanArtikelState extends State<HalamanArtikel> {
  String selectedKategori = 'semua';

  // ============================================================
  // SEMENTARA: data statis (nanti diganti dari Firestore)
  // ============================================================
  final List<Map<String, String>> artikelList = [
    // ... (semua data artikel Anda tetap sama, tidak saya tulis ulang di sini karena panjang)
    // Silakan copy-paste data artikelList dari kode Anda yang lama ke sini.
    // Tapi untuk contoh, saya singkatkan:
    {
      'kategori': 'pelecehan',
      'judul': 'Kekerasan Seksual: Kenali Jenis, Tanda-Tanda, dan Dampaknya pada Korban',
      'deskripsi': 'Kenali berbagai jenis kekerasan seksual...',
      'waktu': '5 menit baca',
      'url': 'https://www.alodokter.com/...',
      'gambar': 'assets/a1.png',
    },
    // ... dst (semua artikel)
  ];
  // ============================================================

  List<Map<String, String>> get filteredArtikel {
    if (selectedKategori == 'semua') return artikelList;
    return artikelList.where((a) => a['kategori'] == selectedKategori).toList();
  }

  Color _getKategoriColor(String kategori) {
    switch (kategori) {
      case 'pelecehan':
        return const Color(0xFFE91E63);
      case 'grooming':
        return const Color(0xFF9C27B0);
      case 'kekerasan':
        return const Color(0xFFFF5722);
      case 'digital':
        return const Color(0xFF2196F3);
      default:
        return Colors.grey;
    }
  }

  Future<void> _launchUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (!await canLaunchUrl(uri)) throw Exception('URL tidak valid');
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka link')),
      );
    }
  }

  void _showArtikelDetail(Map<String, String> artikel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12)],
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          artikel['gambar'] ?? '',
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 200,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.image, size: 60, color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getKategoriColor(artikel['kategori'] ?? '').withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              artikel['kategori'] ?? '',
                              style: TextStyle(
                                fontSize: 12,
                                color: _getKategoriColor(artikel['kategori'] ?? ''),
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Belanosima',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            artikel['waktu'] ?? '',
                            style: const TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'AnticDidone'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        artikel['judul'] ?? '',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A5276),
                          fontFamily: 'Belanosima',
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        artikel['deskripsi'] ?? '',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF2C3E50),
                          height: 1.7,
                          fontFamily: 'AnticDidone',
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _launchUrl(artikel['url'] ?? ''),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1A5276),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 4,
                          ),
                          child: const Text(
                            'Baca Selengkapnya →',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              fontFamily: 'Belanosima',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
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

  @override
  Widget build(BuildContext context) {
    final list = filteredArtikel;
    final bool isEmpty = list.isEmpty;

    return Scaffold(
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
              // ================= HEADER KEMBALI =================
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                      ],
                    ),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_back, size: 18, color: Color(0xFF1A5276)),
                          SizedBox(width: 6),
                          Text(
                            'Kembali',
                            style: TextStyle(
                              color: Color(0xFF1A5276),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              fontFamily: 'Belanosima',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ================= JUDUL =================
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '📚 Artikel Edukasi',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A5276),
                      fontFamily: 'Belanosima',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // ================= FILTER CHIP =================
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildFilterChip('semua', 'Semua'),
                    _buildFilterChip('pelecehan', 'Pelecehan'),
                    _buildFilterChip('grooming', 'Grooming'),
                    _buildFilterChip('kekerasan', 'Kekerasan'),
                    _buildFilterChip('digital', 'Digital'),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ================= LIST / KOSONG =================
              Expanded(
                child: isEmpty
                    ? _buildEmptyState()
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          return _buildArtikelCard(list[index]);
                        },
                      ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  // ================= FILTER CHIP =================
  Widget _buildFilterChip(String value, String label) {
    final isSelected = selectedKategori == value;
    return GestureDetector(
      onTap: () => setState(() => selectedKategori = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1A5276) : Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? const Color(0xFF1A5276) : Colors.grey.shade300,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: const Color(0xFF1A5276).withOpacity(0.3), blurRadius: 6)]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF1A5276),
            fontWeight: FontWeight.bold,
            fontSize: 12,
            fontFamily: 'Belanosima',
          ),
        ),
      ),
    );
  }

  // ================= KARTU ARTIKEL =================
  Widget _buildArtikelCard(Map<String, String> artikel) {
    return GestureDetector(
      onTap: () => _showArtikelDetail(artikel),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Image.asset(
                artikel['gambar'] ?? '',
                height: 90,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 90,
                  color: const Color(0xFFE8EEF8),
                  child: const Icon(Icons.image_outlined, color: Color(0xFF7B9ED9), size: 30),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getKategoriColor(artikel['kategori'] ?? '').withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      artikel['kategori'] ?? '',
                      style: TextStyle(
                        fontSize: 9,
                        color: _getKategoriColor(artikel['kategori'] ?? ''),
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Belanosima',
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    artikel['judul'] ?? '',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A5276),
                      fontFamily: 'Belanosima',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 10, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        artikel['waktu'] ?? '',
                        style: const TextStyle(fontSize: 8, color: Colors.grey, fontFamily: 'AnticDidone'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= EMPTY STATE =================
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.article_outlined,
            size: 80,
            color: const Color(0xFF1A5276).withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada artikel',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1A5276).withOpacity(0.6),
              fontFamily: 'Belanosima',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Artikel akan segera ditambahkan oleh admin',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontFamily: 'AnticDidone',
            ),
          ),
        ],
      ),
    );
  }
}