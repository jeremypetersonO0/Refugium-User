// lib/views/dashboard/profile_page.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/profile_controller.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isEdit = false;
  bool isUploadingPhoto = false;
  bool isLoading = true;
  final ImagePicker _picker = ImagePicker();

  final ProfileController _profileController = ProfileController();

  late final TextEditingController nameController;
  late final TextEditingController birthDateController;
  late final TextEditingController genderController;
  late final TextEditingController provinceController;
  late final TextEditingController cityController;
  late final TextEditingController districtController;
  late final TextEditingController parentGuardianController;
  late final TextEditingController phoneController;

  @override
  void initState() {
    super.initState();
    final data = _profileController.current;
    nameController = TextEditingController(text: data.name);
    birthDateController = TextEditingController(text: data.birthDate);
    genderController = TextEditingController(text: data.gender);
    provinceController = TextEditingController(text: data.province);
    cityController = TextEditingController(text: data.city);
    districtController = TextEditingController(text: data.district);
    parentGuardianController = TextEditingController(text: data.parentGuardianName);
    phoneController = TextEditingController(text: data.phoneNumber);

    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => isLoading = true);
    await _profileController.loadProfile();
    if (mounted) {
      _syncControllersFromProfile();
      setState(() => isLoading = false);
    }
  }

  void _syncControllersFromProfile() {
    final data = _profileController.current;
    nameController.text = data.name;
    // Pastikan birthDate tidak null atau empty
    birthDateController.text = data.birthDate.isNotEmpty ? data.birthDate : '';
    genderController.text = data.gender;
    provinceController.text = data.province;
    cityController.text = data.city;
    districtController.text = data.district;
    parentGuardianController.text = data.parentGuardianName;
    phoneController.text = data.phoneNumber;
  }

  Future<void> _saveData() async {
    try {
      final updated = _profileController.current.copyWith(
        name: nameController.text,
        birthDate: birthDateController.text.isNotEmpty ? birthDateController.text : '',
        gender: genderController.text,
        province: provinceController.text,
        city: cityController.text,
        district: districtController.text,
        parentGuardianName: parentGuardianController.text,
        phoneNumber: phoneController.text,
        profileCompleted: true,
      );
      await _profileController.saveProfile(updated);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Data berhasil disimpan"),
          backgroundColor: Colors.green,
        ),
      );
      setState(() {
        isEdit = false;
      });
    } catch (e) {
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
      maxWidth: 200,
      maxHeight: 200,
      imageQuality: 30,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final sizeInKB = bytes.length / 1024;
    
    if (sizeInKB > 100) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ukuran gambar terlalu besar. Maksimal 100KB.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isUploadingPhoto = true);
    try {
      await _profileController.uploadProfilePhoto(bytes);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Foto profil berhasil diperbarui"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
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

  Future<void> _takePhoto() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 200,
      maxHeight: 200,
      imageQuality: 30,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final sizeInKB = bytes.length / 1024;
    
    if (sizeInKB > 100) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ukuran gambar terlalu besar. Maksimal 100KB.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isUploadingPhoto = true);
    try {
      await _profileController.uploadProfilePhoto(bytes);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Foto profil berhasil diperbarui"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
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

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      try {
        await _profileController.logout();
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/');
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal logout: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    birthDateController.dispose();
    genderController.dispose();
    provinceController.dispose();
    cityController.dispose();
    districtController.dispose();
    parentGuardianController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              } else {
                setState(() {
                  isEdit = true;
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff8AAEE0), Color(0xffffffff)],
          ),
        ),
        child: SafeArea(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF1A5276),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

                      // FOTO PROFIL - Tampilkan dari Base64
                      ValueListenableBuilder<ProfileData>(
                        valueListenable: _profileController.profileNotifier,
                        builder: (context, data, _) {
                          ImageProvider? imageProvider;
                          
                          if (data.profilePhotoBase64.isNotEmpty) {
                            try {
                              final bytes = base64Decode(data.profilePhotoBase64);
                              imageProvider = MemoryImage(bytes);
                            } catch (e) {
                              imageProvider = null;
                            }
                          }
                          
                          return Center(
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                CircleAvatar(
                                  radius: 65,
                                  backgroundColor: Colors.white,
                                  backgroundImage: imageProvider,
                                  child: data.profilePhotoBase64.isEmpty
                                      ? const Icon(Icons.person, size: 70, color: Colors.grey)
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
                                          : const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 8),

                      // Tombol pilih foto (saat edit)
                      if (isEdit)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: isUploadingPhoto ? null : _pickAndUploadPhoto,
                                  icon: const Icon(Icons.photo_library, size: 18),
                                  label: const Text('Pilih dari Galeri'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF1A5276),
                                    side: const BorderSide(color: Color(0xFF1A5276)),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: isUploadingPhoto ? null : _takePhoto,
                                  icon: const Icon(Icons.camera_alt, size: 18),
                                  label: const Text('Ambil Foto'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF1A5276),
                                    side: const BorderSide(color: Color(0xFF1A5276)),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 8),

                      // Status Akun
                      ValueListenableBuilder<ProfileData>(
                        valueListenable: _profileController.profileNotifier,
                        builder: (context, data, _) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: data.accountStatus == 'aktif' 
                                  ? Colors.green.withOpacity(0.15)
                                  : Colors.red.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  data.accountStatus == 'aktif' 
                                      ? Icons.check_circle 
                                      : Icons.cancel,
                                  color: data.accountStatus == 'aktif' 
                                      ? Colors.green 
                                      : Colors.red,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  data.accountStatus == 'aktif' 
                                      ? 'Akun Aktif' 
                                      : 'Akun Nonaktif',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: data.accountStatus == 'aktif' 
                                        ? Colors.green[700]
                                        : Colors.red[700],
                                    fontFamily: 'Belanosima',
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 16),

                      Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              buildItem("Nama Lengkap", nameController),
                              buildItem("Tanggal Lahir", birthDateController),
                              buildItem("Jenis Kelamin", genderController),
                              buildItem("Provinsi", provinceController),
                              buildItem("Kota / Kabupaten", cityController),
                              buildItem("Kecamatan", districtController),
                              buildItem("Nama Orang Tua/Wali", parentGuardianController),
                              buildItem("Nomor HP", phoneController),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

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
                      borderSide: const BorderSide(color: Color(0xFF1A5276), width: 2),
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
        ],
      ),
    );
  }
}