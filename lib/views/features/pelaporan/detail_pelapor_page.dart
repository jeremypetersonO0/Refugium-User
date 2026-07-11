// lib/views/features/pelaporan/detail_pelapor_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../controllers/laporan_controller.dart';
import 'laporan_berhasil_page.dart';

class DetailPelaporanPage extends StatefulWidget {
  final String nama;
  final String email;
  final String tglLahir;
  final String noTelp;

  const DetailPelaporanPage({
    super.key,
    required this.nama,
    required this.email,
    required this.tglLahir,
    required this.noTelp,
  });

  @override
  State<DetailPelaporanPage> createState() => _DetailPelaporanPageState();
}

class _DetailPelaporanPageState extends State<DetailPelaporanPage> {
  final LaporanController _laporanController = LaporanController();

  String jenisKejadian = "";
  String siapaMengalami = "";
  String kenalPelaku = "";
  String sudahAman = "";
  final TextEditingController _kapanController = TextEditingController();
  final TextEditingController _dimanaController = TextEditingController();
  final TextEditingController _ceritaController = TextEditingController();

  bool _isSubmitting = false;

  // ==================== SUBMIT LAPORAN ====================
  Future<void> _submitLaporan() async {
    // 🔥 CEK LOGIN
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda harus login terlebih dahulu untuk melapor.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (jenisKejadian.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jenis kejadian')),
      );
      return;
    }
    if (_ceritaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ceritakan kejadian')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final Map<String, dynamic> dataLaporan = {
        'dataDiri': {
          'nama': widget.nama,
          'email': widget.email,
          'tanggalLahir': widget.tglLahir,
          'noTelp': widget.noTelp,
        },
        'detailKejadian': {
          'jenisKejadian': jenisKejadian,
          'siapaMengalami': siapaMengalami,
          'kapanTerjadi': _kapanController.text,
          'dimanaTerjadi': _dimanaController.text,
          'kenalPelaku': kenalPelaku,
          'sudahAman': sudahAman,
          'cerita': _ceritaController.text,
        },
        'status': 'Diproses',
      };

      await _laporanController.tambahLaporan(dataLaporan);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LaporanBerhasilPage()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim laporan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A5276),
        foregroundColor: Colors.white,
        elevation: 4,
        title: const Text(
          'Detail Pelaporan',
          style: TextStyle(
            fontFamily: 'Belanosima',
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF0F3FA), Color(0xFFB1C9EF)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Isi detail kejadian",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Belanosima',
                    color: Color(0xFF1A5276),
                  ),
                ),
                const SizedBox(height: 20),

                // Card Detail
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Row 1
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildLabel("Jenis Kejadian"),
                                buildDropdown(
                                  jenisKejadian,
                                  ["Pelecehan", "Kekerasan", "Child Grooming", "Ancaman", "Lainnya"],
                                  (value) => setState(() => jenisKejadian = value),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildLabel("Siapa yang Mengalami"),
                                buildDropdown(
                                  siapaMengalami,
                                  ["Saya sendiri", "Teman", "Keluarga", "Orang yang dikenal"],
                                  (value) => setState(() => siapaMengalami = value),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),

                      // Row 2
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildLabel("Kapan Terjadi"),
                                buildTextField(_kapanController, "Tanggal/Bulan/Tahun"),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildLabel("Dimana Kejadiannya"),
                                buildTextField(_dimanaController, "Tempat"),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),

                      // Row 3
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildLabel("Apakah kenal pelaku?"),
                                buildDropdown(
                                  kenalPelaku,
                                  ["Ya", "Tidak"],
                                  (value) => setState(() => kenalPelaku = value),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildLabel("Apakah kamu sudah aman?"),
                                buildDropdown(
                                  sudahAman,
                                  ["Ya", "Tidak", "Belum Yakin"],
                                  (value) => setState(() => sudahAman = value),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),

                      buildLabel("Ceritakan yang Terjadi"),
                      buildTextField(
                        _ceritaController,
                        "Ceritakan dengan detail...",
                        maxLines: 4,
                      ),

                      const SizedBox(height: 20),

                      buildLabel("Sertakan Bukti (Opsional)"),
                      const SizedBox(height: 10),
                      Container(
                        height: 60,
                        width: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFACCFFF),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF7F91AB), width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Color(0xFF1A5276),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitLaporan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A5276),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Kirim Laporan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Belanosima',
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== HELPER ====================
  Widget buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontFamily: 'Belanosima',
        fontSize: 13,
        color: Color(0xFF1A5276),
      ),
    );
  }

  Widget buildDropdown(String value, List<String> items, Function(String) onChanged) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFACCFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF7F91AB), width: 2),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value.isEmpty ? null : value,
          hint: const Text(
            "Pilih",
            style: TextStyle(
              fontFamily: 'AnticDidone',
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          isExpanded: true,
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item,
                style: const TextStyle(
                  fontFamily: 'AnticDidone',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }).toList(),
          onChanged: (val) => onChanged(val!),
        ),
      ),
    );
  }

  Widget buildTextField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFACCFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF7F91AB), width: 2),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(
          fontFamily: 'AnticDidone',
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'AnticDidone',
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(14),
        ),
      ),
    );
  }
}