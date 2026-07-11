import 'package:flutter/material.dart';

class InformationPage extends StatelessWidget {
  const InformationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang Aplikasi', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // LOGO / BANNER APLIKASI
            Center(
              child: Column(
                children: [
                  const Icon(Icons.shield, size: 80, color: Color(0xFF2B7AE8)),
                  const SizedBox(height: 10),
                  const Text(
                    'REFUGIUM',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2B7AE8)),
                  ),
                  Text(
                    'Versi 1.0.0 (Front-End Prototype)',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 15),

            // DESKRIPSI APLIKASI
            const Text(
              'Apa itu Refugium?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Refugium adalah platform perlindungan digital dan ruang aman interaktif yang dirancang khusus untuk anak-anak dan remaja. Aplikasi ini berfokus pada edukasi pencegahan kejahatan siber, pelaporan perundungan, serta analisis keamanan pesan digital.',
              style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
            ),

            const SizedBox(height: 25),

            // TIM PENGEMBANG
            const Text(
              'Tim Pengembang',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Fakultas Sains dan Teknologi, Universitas Airlangga',
              style: TextStyle(fontSize: 12, color: Colors.grey[600], fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 12),
            _buildTeamTile('Rahmadevi Shetyaning Utamy', 'Sistem Informasi - UNAIR', Icons.pallet),
            _buildTeamTile('Andre Benedict Simangunsong', 'Sistem Informasi - UNAIR', Icons.code),
            _buildTeamTile('Inas Ammatullah', 'Sistem Informasi - UNAIR', Icons.assignment),

            const SizedBox(height: 25),

            // KEBIJAKAN PRIVASI
            const Text(
              'Kebijakan Privasi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Semua data laporan dan informasi profil yang diisi di dalam aplikasi ini dilindungi dan hanya digunakan untuk simulasi pengujian sistem serta edukasi internal demi kenyamanan pengguna.',
                style: TextStyle(fontSize: 13, color: Colors.black54, height: 1.4),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamTile(String name, String major, IconData icon) {
    return Card(
      elevation: 0,
      color: Colors.blue.withOpacity(0.05),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF2B7AE8),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(major, style: const TextStyle(fontSize: 13)),
      ),
    );
  }
}