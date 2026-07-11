// lib/views/dashboard/history_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../controllers/laporan_controller.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final LaporanController _laporanController = LaporanController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _getStatusColor(String status) {
    switch (status) {
      case 'Diproses':
        return '#FF9800';
      case 'Selesai':
        return '#4CAF50';
      case 'Ditolak':
        return '#F44336';
      default:
        return '#2196F3';
    }
  }

  String _getStatusIcon(String status) {
    switch (status) {
      case 'Diproses':
        return '⏳';
      case 'Selesai':
        return '✅';
      case 'Ditolak':
        return '❌';
      default:
        return '📋';
    }
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'Tanggal tidak tersedia';
    try {
      final date = timestamp.toDate();
      return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return 'Tanggal tidak tersedia';
    }
  }

  void _showImagePreview(String base64Image) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFF1A5276),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Bukti Laporan',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        fontFamily: 'Belanosima',
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              // Image
              InteractiveViewer(
                child: Image.memory(
                  base64Decode(base64Image),
                  width: double.infinity,
                  height: 400,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Container(
                    height: 400,
                    color: Colors.grey.shade100,
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Gagal memuat gambar',
                            style: TextStyle(
                              color: Colors.grey,
                              fontFamily: 'AnticDidone',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Tombol tutup
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A5276),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Tutup',
                      style: TextStyle(
                        fontFamily: 'Belanosima',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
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
            colors: [Color(0xff8AAEE0), Color(0xffffffff)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 6),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Color(0xFF1A5276),
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      '📋 Riwayat Laporan',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Belanosima',
                        color: Color(0xFF1A5276),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // StreamBuilder
              Expanded(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _laporanController.getLaporanUserStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF1A5276),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 60,
                              color: Colors.red.shade300,
                            ),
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
                            const SizedBox(height: 8),
                            Text(
                              snapshot.error.toString(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                                fontFamily: 'AnticDidone',
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final laporanList = snapshot.data ?? [];

                    if (laporanList.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 80,
                              color: const Color(0xFF1A5276).withOpacity(0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Belum ada laporan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1A5276).withOpacity(0.6),
                                fontFamily: 'Belanosima',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Laporan yang kamu kirim akan muncul di sini',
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

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: laporanList.length,
                      itemBuilder: (context, index) {
                        final laporan = laporanList[index];
                        final status = laporan['status'] ?? 'Diproses';
                        final statusColor = _getStatusColor(status);
                        final statusIcon = _getStatusIcon(status);
                        final createdAt = laporan['createdAt'];
                        final title = laporan['title'] ?? 'Laporan';
                        final description = laporan['description'] ?? '';
                        final hasEvidence = laporan['hasEvidence'] ?? false;
                        final evidenceBase64 = laporan['evidenceBase64'] ?? '';
                        final priority = laporan['priority'] ?? 'normal';
                        final incidentType = laporan['incidentType'] ?? '';
                        final incidentLocation = laporan['incidentLocation'] ?? '';
                        final isSafe = laporan['isSafe'] ?? false;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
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
                            border: Border.all(
                              color: Colors.grey.shade100,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Baris Atas: Title + Status
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Color(0xFF1A5276),
                                        fontFamily: 'Belanosima',
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Color(int.parse(
                                        '0xFF${statusColor.substring(1)}',
                                      )).withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          statusIcon,
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          status,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Color(int.parse(
                                              '0xFF${statusColor.substring(1)}',
                                            )),
                                            fontFamily: 'Belanosima',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 8),

                              // Priority Badge
                              if (priority == 'darurat')
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.warning,
                                        color: Colors.red,
                                        size: 14,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Darurat',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red,
                                          fontFamily: 'Belanosima',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              const SizedBox(height: 8),

                              // Incident Type & Location
                              if (incidentType.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.category,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        incidentType,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF2C3E50),
                                          fontFamily: 'AnticDidone',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              if (incidentLocation.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        incidentLocation,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF2C3E50),
                                          fontFamily: 'AnticDidone',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              // Description
                              if (description.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.description,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          description.length > 100
                                              ? '${description.substring(0, 100)}...'
                                              : description,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey,
                                            fontFamily: 'AnticDidone',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              // Status Aman
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Row(
                                  children: [
                                    Icon(
                                      isSafe ? Icons.security : Icons.warning_amber,
                                      size: 14,
                                      color: isSafe ? Colors.green : Colors.orange,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isSafe ? 'Sudah Aman' : 'Belum Aman',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isSafe ? Colors.green : Colors.orange,
                                        fontFamily: 'Belanosima',
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // ==================== BUKTI GAMBAR (Base64) ====================
                              if (hasEvidence && evidenceBase64.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: GestureDetector(
                                    onTap: () => _showImagePreview(evidenceBase64),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.blue.withOpacity(0.2),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.image,
                                            size: 16,
                                            color: Color(0xFF1A5276),
                                          ),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'Lihat Bukti',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF1A5276),
                                              fontFamily: 'Belanosima',
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.chevron_right,
                                            size: 16,
                                            color: Colors.blue.shade700,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                              const SizedBox(height: 10),
                              const Divider(height: 1),

                              // Footer: Tanggal
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.access_time,
                                      size: 14,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _formatDate(createdAt),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                        fontFamily: 'AnticDidone',
                                      ),
                                    ),
                                    const Spacer(),
                                    // Nomor laporan
                                    Text(
                                      '#${index + 1}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade400,
                                        fontFamily: 'AnticDidone',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}