// lib/controllers/chatshield_controller.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatShieldController {
  static final ChatShieldController _instance = ChatShieldController._internal();
  factory ChatShieldController() => _instance;
  ChatShieldController._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get _user => _auth.currentUser;

  // ============================================================
  // SIMPAN RIWAYAT CHAT
  // ============================================================
  Future<void> saveChatHistory({
    required String inputText,
    required Map<String, dynamic> hasilKlasifikasi,
  }) async {
    if (_user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(_user!.uid)
          .collection('chatShieldHistory')
          .add({
        'inputText': inputText,
        'kategori': hasilKlasifikasi['kategori'] ?? 'Aman',
        'isBerbahaya': hasilKlasifikasi['isBerbahaya'] ?? false,
        'skor': hasilKlasifikasi['skor'] ?? 0,
        'tingkatRisiko': hasilKlasifikasi['tingkatRisiko'] ?? 'Rendah',
        'kataTemuan': hasilKlasifikasi['kataTemuan'] ?? [],
        'rekomendasi': hasilKlasifikasi['rekomendasi'] ?? '',
        'pesan': hasilKlasifikasi['pesan'] ?? '',
        'warna': hasilKlasifikasi['warna']?.value ?? Colors.green.value,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error saving chat history: $e');
    }
  }

  // ============================================================
  // AMBIL STREAM RIWAYAT CHAT
  // ============================================================
  Stream<QuerySnapshot> getHistoryStream() {
    if (_user == null) return const Stream.empty();
    return _firestore
        .collection('users')
        .doc(_user!.uid)
        .collection('chatShieldHistory')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // ============================================================
  // HAPUS SEMUA RIWAYAT
  // ============================================================
  Future<void> clearHistory() async {
    if (_user == null) return;
    final snapshot = await _firestore
        .collection('users')
        .doc(_user!.uid)
        .collection('chatShieldHistory')
        .get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  // ============================================================
  // HAPUS SATU RIWAYAT
  // ============================================================
  Future<void> deleteHistoryItem(String docId) async {
    if (_user == null) return;
    await _firestore
        .collection('users')
        .doc(_user!.uid)
        .collection('chatShieldHistory')
        .doc(docId)
        .delete();
  }
}