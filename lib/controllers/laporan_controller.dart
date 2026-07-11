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
  // TAMBAH LAPORAN BARU
  // ============================================================
  Future<void> tambahLaporan(Map<String, dynamic> dataLaporan) async {
    if (_user == null) {
      throw Exception('User tidak login');
    }

    try {
      // Buat ID laporan otomatis (REF-XXX)
      final counterDoc = await _firestore
          .collection('metadata')
          .doc('laporanCounter')
          .get();
      
      int nextNumber = 1;
      if (counterDoc.exists) {
        nextNumber = (counterDoc.data()?['lastNumber'] ?? 0) + 1;
      }
      
      final String idLaporan = 'REF-${nextNumber.toString().padLeft(3, '0')}';

      // Data lengkap yang akan disimpan
      final Map<String, dynamic> data = {
        'id': idLaporan,
        'userId': _user!.uid,
        'userEmail': _user?.email ?? '', // <-- PERBAIKI (pakai ?. biar aman)
        'status': 'Diproses',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        ...dataLaporan, // Gabungkan dengan data dari form
      };

      // Simpan ke Firestore
      await _firestore.collection('laporan').add(data);

      // Update counter
      await _firestore.collection('metadata').doc('laporanCounter').set({
        'lastNumber': nextNumber,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      notifyListeners();
    } catch (e) {
      throw Exception('Gagal menyimpan laporan: $e');
    }
  }

  // ============================================================
  // AMBIL SEMUA LAPORAN (untuk admin)
  // ============================================================
  Stream<List<Map<String, dynamic>>> getLaporanStream() {
    return _firestore
        .collection('laporan')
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
  // AMBIL LAPORAN MILIK USER SAJA (untuk riwayat)
  // ============================================================
  Stream<List<Map<String, dynamic>>> getLaporanUserStream() {
    if (_user == null) return Stream.value([]);
    return _firestore
        .collection('laporan')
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
  // UPLOAD BUKTI (gambar) ke Firebase Storage
  // ============================================================
  Future<String> uploadBukti(String path) async {
    // Implementasi upload gambar ke Storage
    // (Sesuaikan dengan cara upload yang Anda inginkan)
    // Contoh sederhana: return URL dummy
    return 'https://example.com/bukti.jpg';
  }

  // ============================================================
  // (Opsional) UPDATE STATUS LAPORAN (untuk admin)
  // ============================================================
  Future<void> updateStatusLaporan(String docId, String statusBaru) async {
    try {
      await _firestore.collection('laporan').doc(docId).update({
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
      await _firestore.collection('laporan').doc(docId).delete();
      notifyListeners();
    } catch (e) {
      throw Exception('Gagal hapus laporan: $e');
    }
  }
}