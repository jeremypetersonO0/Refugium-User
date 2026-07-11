// lib/controllers/laporan_controller.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LaporanController extends ChangeNotifier {
  static final LaporanController _instance = LaporanController._internal();
  factory LaporanController() => _instance;
  LaporanController._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get _user => _auth.currentUser;

  // ============================================================
  // TAMBAH LAPORAN BARU - Menggunakan collection 'reports'
  // ============================================================
  Future<void> tambahLaporan(Map<String, dynamic> dataLaporan) async {
    if (_user == null) {
      throw Exception('User tidak login');
    }

    try {
      // Data lengkap yang akan disimpan sesuai struktur collection 'reports'
      final Map<String, dynamic> data = {
  'userId': _user!.uid,
  'userEmail': _user?.email ?? '',
  'status': 'Diproses',
  'createdAt': FieldValue.serverTimestamp(),
  'updatedAt': FieldValue.serverTimestamp(),
  'isSeedData': false,
  'isAnonymous': dataLaporan['isAnonymous'] ?? false,
  'reportReceived': true,
  'reportResolved': false,
  'processedByAdmin': false,
  'title': dataLaporan['title'] ?? 'Laporan Baru',
  'description': dataLaporan['description'] ?? '',
  'incidentType': dataLaporan['jenisKejadian'] ?? '',
  'incidentDate': dataLaporan['kapanTerjadi'] ?? '',
  'incidentLocation': dataLaporan['dimanaTerjadi'] ?? '',
  'priority': dataLaporan['priority'] ?? 'normal',
  'victim': dataLaporan['siapaMengalami'] ?? '',
  'knowsPerpetrator': dataLaporan['kenalPelaku'] ?? '',
  'isSafe': dataLaporan['sudahAman'] == 'Ya' ? true : false,
  'forwardToAgency': false,
  'reporterName': dataLaporan['reporterName'] ?? '',
  'reporterEmail': dataLaporan['reporterEmail'] ?? _user?.email ?? '',
  'phoneNumber': dataLaporan['phoneNumber'] ?? '',
  'birthDate': dataLaporan['birthDate'] ?? '',
  'adminNotes': '',
  'assignedAdminId': '',
  'assignedAdminName': '',
  'assignedAdminEmail': '',
  'evidenceUrl': dataLaporan['evidenceUrl'] ?? '', // <-- FIELD UNTUK BUKTI
  'acceptedAt': null,
  'completedAt': null,
  'forwardedAt': null,
  'forwardedTo': '',
  'processingStartedAt': null,
  'lastUpdatedByAdminId': '',
  'lastUpdatedByAdminName': '',
  'lastUpdatedByAdminEmail': '',
// Di bagian tambahLaporan, tambahkan field untuk Base64
'evidenceBase64': dataLaporan['evidenceBase64'] ?? '',
'hasEvidence': dataLaporan['hasEvidence'] ?? false,
};

      // Simpan ke Firestore collection 'reports'
      await _firestore.collection('reports').add(data);

      // Update reportCount di collection users
      await _firestore.collection('users').doc(_user!.uid).update({
        'reportCount': FieldValue.increment(1),
      });

      notifyListeners();
    } catch (e) {
      throw Exception('Gagal menyimpan laporan: $e');
    }
  }

  // ============================================================
  // AMBIL SEMUA LAPORAN (untuk admin) - dari collection 'reports'
  // ============================================================
  Stream<List<Map<String, dynamic>>> getLaporanStream() {
    return _firestore
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'docId': doc.id,
          ...data,
        };
      }).toList();
    });
  }

  // ============================================================
  // AMBIL LAPORAN MILIK USER SAJA (untuk riwayat) - dari collection 'reports'
  // ============================================================
  Stream<List<Map<String, dynamic>>> getLaporanUserStream() {
    if (_user == null) return Stream.value([]);
    return _firestore
        .collection('reports')
        .where('userId', isEqualTo: _user!.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'docId': doc.id,
          ...data,
        };
      }).toList();
    });
  }

  // ============================================================
  // (Opsional) UPDATE STATUS LAPORAN (untuk admin)
  // ============================================================
  Future<void> updateStatusLaporan(String docId, String statusBaru) async {
    try {
      await _firestore.collection('reports').doc(docId).update({
        'status': statusBaru,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      notifyListeners();
    } catch (e) {
      throw Exception('Gagal update status: $e');
    }
  }

  // ============================================================
  // (Opsional) HAPUS LAPORAN (untuk admin)
  // ============================================================
  Future<void> hapusLaporan(String docId) async {
    try {
      await _firestore.collection('reports').doc(docId).delete();
      notifyListeners();
    } catch (e) {
      throw Exception('Gagal hapus laporan: $e');
    }
  }
}