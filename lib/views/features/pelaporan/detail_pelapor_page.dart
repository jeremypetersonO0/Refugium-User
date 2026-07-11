// lib/views/features/pelaporan/detail_pelapor_page.dart
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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
  final ImagePicker _picker = ImagePicker();

  String jenisKejadian = "";
  String siapaMengalami = "";
  String kenalPelaku = "";
  String sudahAman = "";
  final TextEditingController _kapanController = TextEditingController();
  final TextEditingController _dimanaController = TextEditingController();
  final TextEditingController _ceritaController = TextEditingController();

  File? _selectedImage;
  String? _imageBase64;
  bool _isSubmitting = false;

  // ==================== PILIH GAMBAR ====================
  Future<void> _pickImage() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 300, // Kompres lebih kecil
        maxHeight: 300,
        imageQuality: 40, // Kualitas lebih rendah
      );
      
      if (picked != null) {
        final file = File(picked.path);
        final sizeInBytes = await file.length();
        final sizeInMB = sizeInBytes / (1024 * 1024);
        
        if (sizeInMB > 1) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ukuran gambar terlalu besar. Maksimal 1MB.'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
        
        // Konversi ke Base64
        final bytes = await file.readAsBytes();
        final base64 = base64Encode(bytes);
        
        setState(() {
          _selectedImage = file;
          _imageBase64 = base64;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==================== AMBIL GAMBAR DARI KAMERA ====================
  Future<void> _takePhoto() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 300,
        maxHeight: 30,
        imageQuality: 40,
      );
      
      if (picked != null) {
        final file = File(picked.path);
        final sizeInBytes = await file.length();
        final sizeInMB = sizeInBytes / (1024 * 1024);
        
        if (sizeInMB > 1) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ukuran gambar terlalu besar. Maksimal 1MB.'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
        
        final bytes = await file.readAsBytes();
        final base64 = base64Encode(bytes);
        
        setState(() {
          _selectedImage = file;
          _imageBase64 = base64;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==================== HAPUS GAMBAR ====================
  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _imageBase64 = null;
    });
  }

  // ==================== SUBMIT LAPORAN ====================
  Future<void> _submitLaporan() async {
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
      // Data sesuai struktur collection 'reports'
      final Map<String, dynamic> dataLaporan = {
        'reporterName': widget.nama,
        'reporterEmail': widget.email,
        'birthDate': widget.tglLahir,
        'phoneNumber': widget.noTelp,
        'jenisKejadian': jenisKejadian,
        'siapaMengalami': siapaMengalami,
        'kapanTerjadi': _kapanController.text,
        'dimanaTerjadi': _dimanaController.text,
        'kenalPelaku': kenalPelaku,
        'sudahAman': sudahAman,
        'description': _ceritaController.text,
        'title': jenisKejadian,
        'priority': 'normal',
        'isAnonymous': false,
        'incidentType': jenisKejadian,
        'victim': siapaMengalami,
        'knowsPerpetrator': kenalPelaku,
        'isSafe': sudahAman == 'Ya' ? true : false,
        'evidenceBase64': _imageBase64 ?? '', // Simpan Base64 di Firestore
        'hasEvidence': _imageBase64 != null,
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

                      // ==================== FITUR UPLOAD BUKTI ====================
                      buildLabel("Sertakan Bukti (Opsional)"),
                      const SizedBox(height: 10),
                      
                      // Tampilkan preview gambar jika ada
                      if (_selectedImage != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _selectedImage!,
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: GestureDetector(
                                  onTap: _removeImage,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      
                      // Tombol pilih gambar
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                height: 60,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFACCFFF),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFF7F91AB),
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _selectedImage != null 
                                          ? Icons.check_circle 
                                          : Icons.photo_library,
                                      color: _selectedImage != null 
                                          ? Colors.green 
                                          : const Color(0xFF1A5276),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _selectedImage != null 
                                          ? 'Gambar Terpilih' 
                                          : 'Pilih dari Galeri',
                                      style: const TextStyle(
                                        fontFamily: 'Belanosima',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: Color(0xFF1A5276),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GestureDetector(
                              onTap: _takePhoto,
                              child: Container(
                                height: 60,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFACCFFF),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFF7F91AB),
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.camera_alt,
                                      color: Color(0xFF1A5276),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Ambil Foto',
                                      style: TextStyle(
                                        fontFamily: 'Belanosima',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: Color(0xFF1A5276),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Format: JPG, PNG (Maksimal 1MB, disimpan sebagai Base64)',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                          fontFamily: 'AnticDidone',
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      if (_selectedImage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Ukuran: ${(_selectedImage!.lengthSync() / 1024 / 1024).toStringAsFixed(2)} MB',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green.shade700,
                              fontFamily: 'AnticDidone',
                            ),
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