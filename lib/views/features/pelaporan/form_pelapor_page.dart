// lib/views/features/pelaporan/form_pelapor_page.dart
import 'package:flutter/material.dart';
import 'detail_pelapor_page.dart';

class FormPelaporanPage extends StatefulWidget {
  const FormPelaporanPage({super.key});

  @override
  State<FormPelaporanPage> createState() => _FormPelaporanPageState();
}

class _FormPelaporanPageState extends State<FormPelaporanPage> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _tglLahirController = TextEditingController();
  final TextEditingController _noTelpController = TextEditingController();

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _tglLahirController.dispose();
    _noTelpController.dispose();
    super.dispose();
  }

  void _lanjutKeDetail() {
    if (_namaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama lengkap wajib diisi')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPelaporanPage(
          nama: _namaController.text,
          email: _emailController.text,
          tglLahir: _tglLahirController.text,
          noTelp: _noTelpController.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF0F3FA), Color(0xFFB1C9EF)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Image.asset("assets/background_lapor.png", fit: BoxFit.contain),
              ),
              Positioned(
                bottom: 20,
                right: 20,
                child: Image.asset("assets/maskot2.png", height: 140),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 60),
                    const Text(
                      "Form Pelaporan",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Belanosima',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                      ),
                      child: Row(
                        children: [
                          Image.asset("assets/lapor2.png", height: 40),
                          const SizedBox(width: 12),
                          const Text(
                            "Informasi Pelapor",
                            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600, fontFamily: 'Belanosima'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    buildLabel("Nama Lengkap"),
                    buildTextField(_namaController, "Masukkan nama lengkap"),
                    const SizedBox(height: 15),
                    buildLabel("Email"),
                    buildTextField(_emailController, "abc@gmail.com"),
                    const SizedBox(height: 15),
                    buildLabel("Tanggal Lahir"),
                    buildTextField(_tglLahirController, "tanggal/bulan/tahun"),
                    const SizedBox(height: 15),
                    buildLabel("Nomor telepon"),
                    buildTextField(_noTelpController, "Masukkan nomor telepon"),
                    const SizedBox(height: 25),
                    GestureDetector(
                      onTap: _lanjutKeDetail,
                      child: Container(
                        width: double.infinity,
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: const [BoxShadow(color: Color(0xFF5F9AEC), blurRadius: 10)],
                        ),
                        child: const Center(
                          child: Text(
                            "Selanjutnya →",
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 150),
                  ],
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.arrow_back, size: 18),
                        SizedBox(width: 5),
                        Text("Kembali", style: TextStyle(fontFamily: 'Belanosima', fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w500, fontFamily: 'Belanosima'),
    );
  }

  Widget buildTextField(TextEditingController controller, String hint) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFACCFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF7F91AB), width: 2),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(fontFamily: 'AnticDidone', fontWeight: FontWeight.bold, fontSize: 12),
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(14),
        ),
      ),
    );
  }
}