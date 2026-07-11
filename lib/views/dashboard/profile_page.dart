// lib/views/dashboard/profile_page.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../../controllers/profile_controller.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isEdit = false;
  bool isUploadingPhoto = false;
  final ImagePicker _picker = ImagePicker();

  // Ambil instance ProfileController
  final ProfileController _profileController = ProfileController();

  late final TextEditingController namaController;
  late final TextEditingController tanggalController;
  late final TextEditingController genderController;
  late final TextEditingController provinsiController;
  late final TextEditingController kotaController;
  late final TextEditingController kecamatanController;
  late final TextEditingController orangTuaController;
  late final TextEditingController noHpController;

  @override
  void initState() {
    super.initState();
    final data = _profileController.current;
    namaController = TextEditingController(text: data.nama);
    tanggalController = TextEditingController(text: data.tanggalLahir);
    genderController = TextEditingController(text: data.jenisKelamin);
    provinsiController = TextEditingController(text: data.provinsi);
    kotaController = TextEditingController(text: data.kota);
    kecamatanController = TextEditingController(text: data.kecamatan);
    orangTuaController = TextEditingController(text: data.orangTua);
    noHpController = TextEditingController(text: data.noHp);

    _profileController.loadProfile().then((_) {
      if (!mounted) return;
      _syncControllersFromProfile();
    });
  }

  void _syncControllersFromProfile() {
    final data = _profileController.current;
    setState(() {
      namaController.text = data.nama;
      tanggalController.text = data.tanggalLahir;
      genderController.text = data.jenisKelamin;
      provinsiController.text = data.provinsi;
      kotaController.text = data.kota;
      kecamatanController.text = data.kecamatan;
      orangTuaController.text = data.orangTua;
      noHpController.text = data.noHp;
    });
  }

  Future<void> _saveData() async {
    try {
      final updated = _profileController.current.copyWith(
        nama: namaController.text,
        tanggalLahir: tanggalController.text,
        jenisKelamin: genderController.text,
        provinsi: provinsiController.text,
        kota: kotaController.text,
        kecamatan: kecamatanController.text,
        orangTua: orangTuaController.text,
        noHp: noHpController.text,
      );
      await _profileController.saveProfile(updated);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Data berhasil disimpan"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal menyimpan data: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => isUploadingPhoto = true);
    try {
      final bytes = await picked.readAsBytes();
      final extension =
          picked.name.contains('.') ? picked.name.split('.').last : 'jpg';
      await _profileController.uploadProfilePhoto(bytes, extension: extension);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Foto profil berhasil diperbarui"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal upload foto: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => isUploadingPhoto = false);
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    tanggalController.dispose();
    genderController.dispose();
    provinsiController.dispose();
    kotaController.dispose();
    kecamatanController.dispose();
    orangTuaController.dispose();
    noHpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ================= APP BAR MODERN =================
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A5276),
        foregroundColor: Colors.white,
        elevation: 2,
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            fontFamily: 'Belanosima',
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(isEdit ? Icons.save : Icons.edit),
            onPressed: () async {
              if (isEdit) {
                await _saveData();
              }
              setState(() {
                isEdit = !isEdit;
              });
            },
          ),
        ],
      ),

      // ================= BODY =================
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff8AAEE0), Color(0xffffffff)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 10),

                // FOTO PROFIL
                ValueListenableBuilder<ProfileData>(
                  valueListenable: _profileController.profileNotifier,
                  builder: (context, data, _) {
                    return Center(
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 65,
                            backgroundColor: Colors.white,
                            backgroundImage: data.fotoUrl.isNotEmpty
                                ? NetworkImage(data.fotoUrl)
                                : null,
                            child: data.fotoUrl.isEmpty
                                ? const Icon(Icons.person,
                                    size: 70, color: Colors.grey)
                                : null,
                          ),
                          if (isEdit)
                            GestureDetector(
                              onTap: isUploadingPhoto ? null : _pickAndUploadPhoto,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF1A5276),
                                  shape: BoxShape.circle,
                                ),
                                child: isUploadingPhoto
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.camera_alt,
                                        size: 20, color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // ================= CARD FORM =================
                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        buildItem("Nama Lengkap", namaController),
                        buildItem("Tanggal Lahir", tanggalController),
                        buildItem("Jenis Kelamin", genderController),
                        buildItem("Provinsi", provinsiController),
                        buildItem("Kota / Kabupaten", kotaController),
                        buildItem("Kecamatan", kecamatanController),
                        buildItem("Nama Orang Tua", orangTuaController),
                        buildItem("Nomor HP", noHpController),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // ================= TOMBOL SIMPAN (jika mode edit) =================
                if (isEdit)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A5276),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Simpan Perubahan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Belanosima',
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= BUILD ITEM =================
  Widget buildItem(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              fontFamily: 'Belanosima',
              color: Color(0xFF1A5276),
            ),
          ),
          const SizedBox(height: 6),
          isEdit
              ? TextField(
                  controller: controller,
                  style: const TextStyle(
                    fontFamily: 'AnticDidone',
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFB1C9EF)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFB1C9EF)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: Color(0xFF1A5276), width: 2),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF0F3FA),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                )
              : Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F3FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    controller.text.isEmpty ? "-" : controller.text,
                    style: const TextStyle(
                      fontFamily: 'AnticDidone',
                      fontSize: 15,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                ),
          const SizedBox(height: 4),
          const Divider(height: 0, color: Colors.transparent),
        ],
      ),
    );
  }
}