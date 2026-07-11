// lib/controllers/chatshield_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatShieldController {
  static final ChatShieldController _instance = ChatShieldController._internal();
  factory ChatShieldController() => _instance;
  ChatShieldController._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get _user => _auth.currentUser;

  CollectionReference get _historyRef =>
      _firestore.collection('users').doc(_user!.uid).collection('chatShieldHistory');

  Future<void> saveChatHistory({
    required String inputText,
    required String category,
    required int confidence,
    required String risk,
    required bool isSafe,
    required List<String> reasons,
    required List<String> recommendations,
  }) async {
    if (_user == null) return;
    await _historyRef.add({
      'inputText': inputText,
      'category': category,
      'confidence': confidence,
      'risk': risk,
      'isSafe': isSafe,
      'reasons': reasons,
      'recommendations': recommendations,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getHistoryStream() {
    if (_user == null) return const Stream.empty();
    return _historyRef.orderBy('timestamp', descending: true).snapshots();
  }

  Future<void> clearHistory() async {
    if (_user == null) return;
    final snapshot = await _historyRef.get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}