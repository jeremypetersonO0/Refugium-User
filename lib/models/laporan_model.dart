import 'dart:convert';

class LaporanModel {
  final String? id;
  final String kategori; // pelecehan, grooming, kekerasan, digital, dll.
  final String judul;
  final String deskripsi;
  final String tanggalKejadian;
  final String tanggalLapor;
  final String status; // Pending, Diproses, Selesai
  final String? buktiPath; // Path gambar atau URL bukti yang di-upload
  final String? catatanAdmin; // Umpan balik dari admin/konselor

  LaporanModel({
    this.id,
    required this.kategori,
    required this.judul,
    required this.deskripsi,
    required this.tanggalKejadian,
    required this.tanggalLapor,
    this.status = 'Pending',
    this.buktiPath,
    this.catatanAdmin,
  });

  // Mengubah objek Laporan ke Map (JSON) untuk dikirim ke Database/Admin
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kategori': kategori,
      'judul': judul,
      'deskripsi': deskripsi,
      'tanggalKejadian': tanggalKejadian,
      'tanggalLapor': tanggalLapor,
      'status': status,
      'buktiPath': buktiPath,
      'catatanAdmin': catatanAdmin,
    };
  }

  // Membuat objek Laporan dari Map (JSON) yang diterima dari Database/Admin
  factory LaporanModel.fromMap(Map<String, dynamic> map) {
    return LaporanModel(
      id: map['id']?.toString(),
      kategori: map['kategori'] ?? '',
      judul: map['judul'] ?? '',
      deskripsi: map['deskripsi'] ?? '',
      tanggalKejadian: map['tanggalKejadian'] ?? '',
      tanggalLapor: map['tanggalLapor'] ?? '',
      status: map['status'] ?? 'Pending',
      buktiPath: map['buktiPath'],
      catatanAdmin: map['catatanAdmin'],
    );
  }

  // Helper untuk mempermudah konversi String JSON
  String toJson() => json.encode(toMap());
  factory LaporanModel.fromJson(String source) => LaporanModel.fromMap(json.decode(source));

  // Fungsi CopyWith untuk mempermudah update status laporan di sisi admin/user
  LaporanModel copyWith({
    String? id,
    String? kategori,
    String? judul,
    String? deskripsi,
    String? tanggalKejadian,
    String? tanggalLapor,
    String? status,
    String? buktiPath,
    String? catatanAdmin,
  }) {
    return LaporanModel(
      id: id ?? this.id,
      kategori: kategori ?? this.kategori,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      tanggalKejadian: tanggalKejadian ?? this.tanggalKejadian,
      tanggalLapor: tanggalLapor ?? this.tanggalLapor,
      status: status ?? this.status,
      buktiPath: buktiPath ?? this.buktiPath,
      catatanAdmin: catatanAdmin ?? this.catatanAdmin,
    );
  }
}