// lib/controllers/profile_controller.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';

class ProfileData {
  final String uid;
  final String nama;
  final String tanggalLahir;
  final String jenisKelamin;
  final String provinsi;
  final String kota;
  final String kecamatan;
  final String orangTua;
  final String noHp;
  final String fotoUrl;

  const ProfileData({
    this.uid = '',
    this.nama = '',
    this.tanggalLahir = '',
    this.jenisKelamin = '',
    this.provinsi = '',
    this.kota = '',
    this.kecamatan = '',
    this.orangTua = '',
    this.noHp = '',
    this.fotoUrl = '',
  });

  ProfileData copyWith({
    String? uid,
    String? nama,
    String? tanggalLahir,
    String? jenisKelamin,
    String? provinsi,
    String? kota,
    String? kecamatan,
    String? orangTua,
    String? noHp,
    String? fotoUrl,
  }) {
    return ProfileData(
      uid: uid ?? this.uid,
      nama: nama ?? this.nama,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      provinsi: provinsi ?? this.provinsi,
      kota: kota ?? this.kota,
      kecamatan: kecamatan ?? this.kecamatan,
      orangTua: orangTua ?? this.orangTua,
      noHp: noHp ?? this.noHp,
      fotoUrl: fotoUrl ?? this.fotoUrl,
    );
  }

  factory ProfileData.fromMap(Map<String, dynamic> map, String uid) {
    return ProfileData(
      uid: uid,
      nama: map['nama'] ?? '',
      tanggalLahir: map['tanggal_lahir'] ?? '',
      jenisKelamin: map['jenis_kelamin'] ?? '',
      provinsi: map['provinsi'] ?? '',
      kota: map['kota'] ?? '',
      kecamatan: map['kecamatan'] ?? '',
      orangTua: map['orang_tua'] ?? '',
      noHp: map['no_hp'] ?? '',
      fotoUrl: map['foto_url'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'tanggal_lahir': tanggalLahir,
      'jenis_kelamin': jenisKelamin,
      'provinsi': provinsi,
      'kota': kota,
      'kecamatan': kecamatan,
      'orang_tua': orangTua,
      'no_hp': noHp,
      'foto_url': fotoUrl,
    };
  }
}

class ProfileController extends ChangeNotifier {
  // ===== SINGLETON PATTERN =====
  static final ProfileController _instance = ProfileController._internal();
  factory ProfileController() => _instance;
  ProfileController._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  ProfileData _current = const ProfileData();
  ProfileData get current => _current;

  final ValueNotifier<ProfileData> profileNotifier = ValueNotifier(const ProfileData());

  Future<void> loadProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final doc = await _firestore.collection('profiles').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        _current = ProfileData.fromMap(data, user.uid);
      } else {
        _current = ProfileData(uid: user.uid);
      }
      profileNotifier.value = _current;
      notifyListeners();
    } catch (e) {
      print('Error loading profile: $e');
    }
  }

  Future<void> saveProfile(ProfileData newData) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('profiles').doc(user.uid).set(
        newData.toMap(),
        SetOptions(merge: true),
      );
      _current = newData;
      profileNotifier.value = _current;
      notifyListeners();
    } catch (e) {
      print('Error saving profile: $e');
    }
  }

  Future<void> uploadProfilePhoto(Uint8List bytes, {String extension = 'jpg'}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final ref = _storage.ref().child('profile_photos/${user.uid}.$extension');
      await ref.putData(bytes);
      final downloadUrl = await ref.getDownloadURL();

      await _firestore.collection('profiles').doc(user.uid).set(
        {'foto_url': downloadUrl},
        SetOptions(merge: true),
      );

      _current = _current.copyWith(fotoUrl: downloadUrl);
      profileNotifier.value = _current;
      notifyListeners();
    } catch (e) {
      print('Error uploading photo: $e');
    }
  }
}