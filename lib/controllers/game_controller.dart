// lib/controllers/game_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GameController {
  static final GameController _instance = GameController._internal();
  factory GameController() => _instance;
  GameController._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get _user => _auth.currentUser;

  DocumentReference get _docRef =>
      _firestore.collection('users').doc(_user!.uid).collection('gameProgress').doc('progress');

  Future<void> saveCompletedGames(Set<String> completedGames) async {
    if (_user == null) return;
    await _docRef.set({
      'completedGames': completedGames.toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Set<String>> loadCompletedGames() async {
    if (_user == null) return {};
    final snapshot = await _docRef.get();
    if (snapshot.exists) {
      final data = snapshot.data() as Map<String, dynamic>;
      final list = (data['completedGames'] as List?)?.cast<String>() ?? [];
      return Set<String>.from(list);
    }
    return {};
  }

  // Tandai selesai
  Future<void> markGameCompleted(String gameId) async {
    if (_user == null) return;
    final current = await loadCompletedGames();
    current.add(gameId);
    await saveCompletedGames(current);
  }

  // Reset satu game
  Future<void> resetGame(String gameId) async {
    if (_user == null) return;
    final current = await loadCompletedGames();
    current.remove(gameId);
    await saveCompletedGames(current);
  }

  // Reset semua
  Future<void> resetAllGames() async {
    if (_user == null) return;
    await _docRef.delete();
  }
}