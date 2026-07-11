// lib/controllers/profile_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:typed_data';

class ProfileData {
  final String uid;
  final String name;
  final String birthDate;
  final String gender;
  final String province;
  final String city;
  final String district;
  final String parentGuardianName;
  final String phoneNumber;
  final String profilePhotoBase64;
  final String email;
  final String accountStatus;
  final bool profileCompleted;
  final bool isActive;
  final int reportCount;

  const ProfileData({
    this.uid = '',
    this.name = '',
    this.birthDate = '',
    this.gender = '',
    this.province = '',
    this.city = '',
    this.district = '',
    this.parentGuardianName = '',
    this.phoneNumber = '',
    this.profilePhotoBase64 = '',
    this.email = '',
    this.accountStatus = 'aktif',
    this.profileCompleted = false,
    this.isActive = true,
    this.reportCount = 0,
  });

  ProfileData copyWith({
    String? uid,
    String? name,
    String? birthDate,
    String? gender,
    String? province,
    String? city,
    String? district,
    String? parentGuardianName,
    String? phoneNumber,
    String? profilePhotoBase64,
    String? email,
    String? accountStatus,
    bool? profileCompleted,
    bool? isActive,
    int? reportCount,
  }) {
    return ProfileData(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      province: province ?? this.province,
      city: city ?? this.city,
      district: district ?? this.district,
      parentGuardianName: parentGuardianName ?? this.parentGuardianName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePhotoBase64: profilePhotoBase64 ?? this.profilePhotoBase64,
      email: email ?? this.email,
      accountStatus: accountStatus ?? this.accountStatus,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      isActive: isActive ?? this.isActive,
      reportCount: reportCount ?? this.reportCount,
    );
  }

  factory ProfileData.fromMap(Map<String, dynamic> map, String uid) {
    return ProfileData(
      uid: uid,
      name: map['name'] ?? '',
      birthDate: map['birthDate'] != null 
          ? (map['birthDate'] as Timestamp).toDate().toString().split(' ')[0]
          : '',
      gender: map['gender'] ?? '',
      province: map['province'] ?? '',
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      parentGuardianName: map['parentGuardianName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      profilePhotoBase64: map['profilePhotoBase64'] ?? '',
      email: map['email'] ?? '',
      accountStatus: map['accountStatus'] ?? 'aktif',
      profileCompleted: map['profileCompleted'] ?? false,
      isActive: map['isActive'] ?? true,
      reportCount: map['reportCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'birthDate': birthDate.isNotEmpty ? birthDate : null, // <-- PERBAIKAN: tambah birthDate
      'gender': gender,
      'province': province,
      'city': city,
      'district': district,
      'parentGuardianName': parentGuardianName,
      'phoneNumber': phoneNumber,
      'profilePhotoBase64': profilePhotoBase64,
      'profileCompleted': profileCompleted,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

class ProfileController extends ChangeNotifier {
  static final ProfileController _instance = ProfileController._internal();
  factory ProfileController() => _instance;
  ProfileController._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  ProfileData _current = const ProfileData();
  ProfileData get current => _current;

  final ValueNotifier<ProfileData> profileNotifier = ValueNotifier(const ProfileData());

  Future<void> loadProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        _current = ProfileData.fromMap(data, user.uid);
      } else {
        // Buat data default jika belum ada
        _current = ProfileData(
          uid: user.uid,
          email: user.email ?? '',
          accountStatus: 'aktif',
          isActive: true,
          profileCompleted: false,
        );
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'email': user.email ?? '',
          'name': '',
          'nameLowercase': '',
          'birthDate': null,
          'gender': '',
          'province': '',
          'city': '',
          'district': '',
          'parentGuardianName': '',
          'phoneNumber': '',
          'accountStatus': 'aktif',
          'isActive': true,
          'profileCompleted': false,
          'profilePhotoBase64': '',
          'reportCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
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
      final Map<String, dynamic> updateData = {
        'name': newData.name,
        'birthDate': newData.birthDate.isNotEmpty ? newData.birthDate : null, // <-- PERBAIKAN
        'gender': newData.gender,
        'province': newData.province,
        'city': newData.city,
        'district': newData.district,
        'parentGuardianName': newData.parentGuardianName,
        'phoneNumber': newData.phoneNumber,
        'profilePhotoBase64': newData.profilePhotoBase64,
        'profileCompleted': newData.profileCompleted,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      await _firestore.collection('users').doc(user.uid).update(updateData);
      _current = newData;
      profileNotifier.value = _current;
      notifyListeners();
    } catch (e) {
      print('Error saving profile: $e');
      rethrow;
    }
  }

  // Upload foto profil dengan Base64 (tanpa Firebase Storage)
  Future<void> uploadProfilePhoto(Uint8List bytes) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // Konversi ke Base64
      final base64String = base64Encode(bytes);
      
      // Simpan ke Firestore
      await _firestore.collection('users').doc(user.uid).update(
        {'profilePhotoBase64': base64String},
      );

      _current = _current.copyWith(profilePhotoBase64: base64String);
      profileNotifier.value = _current;
      notifyListeners();
    } catch (e) {
      print('Error uploading photo: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}