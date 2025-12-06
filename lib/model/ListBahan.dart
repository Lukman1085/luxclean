import 'package:flutter/material.dart';
import 'package:laundry_service_app/utils/LSImages.dart';

// 1. Model Bahan (Anak)
class BahanModel {
  String nama;
  int harga;
  String imagePath;
  int jumlah;
  String kategori; // Pastikan ini ada

  BahanModel(
      {required this.nama,
      required this.harga,
      required this.imagePath,
      this.jumlah = 0,
      this.kategori = ""});

  // UBAH KE JSON (Supaya bisa dikirim ke Firebase)
  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'harga': harga,
      'imagePath': imagePath, // Pastikan path string, bukan IconData
      // 'jumlah' tidak perlu disimpan ke DB master menu, karena itu data user
    };
  }

  // UBAH DARI JSON (Supaya bisa dibaca App)
  factory BahanModel.fromMap(Map<String, dynamic> map) {
    return BahanModel(
      nama: map['nama'] ?? '',
      harga: map['harga'] ?? 0,
      imagePath: map['imagePath'] ?? '',
      jumlah: 0, // Reset jumlah saat ambil baru
    );
  }
}

// 2. Model Kategori (Induk)
class PakaianCategory {
  String namaKategori;
  List<BahanModel> daftarBahan;

  PakaianCategory({required this.namaKategori, required this.daftarBahan});

  // UBAH KE JSON
  Map<String, dynamic> toMap() {
    return {
      'nama_kategori': namaKategori,
      // Kita ubah list object menjadi list map
      'items': daftarBahan.map((e) => e.toMap()).toList(),
    };
  }

  // UBAH DARI JSON
  factory PakaianCategory.fromMap(Map<String, dynamic> map) {
    return PakaianCategory(
      namaKategori: map['nama_kategori'] ?? '',
      daftarBahan: List<BahanModel>.from(
          (map['items'] as List).map((e) => BahanModel.fromMap(e))),
    );
  }

  int get totalItemTerpilih {
    int total = 0;
    for (var bahan in daftarBahan) {
      total += bahan.jumlah;
    }
    return total;
  }
}

// Letakkan ini di file yang sama dengan variabel 'dataLaundry' kamu
// Atau import 'dataLaundry' ke CheckoutScreen lalu taruh fungsi ini di sana

void resetKeranjangBelanja() {
  // Loop semua kategori (Jas, Celana, dll)
  for (var category in dataLaundry) {
    // Loop semua item di dalam kategori tersebut
    for (var item in category.daftarBahan) {
      // SETEL ULANG KE 0
      item.jumlah = 0;
    }
  }
}

List<PakaianCategory> dataLaundry = [
  PakaianCategory(
    namaKategori: "Jas",
    daftarBahan: [
      BahanModel(nama: "Wol"),
      BahanModel(nama: "Drill"),
      BahanModel(nama: "Twill"),
      BahanModel(nama: "Gabardine"),
      BahanModel(nama: "Tweed"),
      BahanModel(nama: "Sharkskin"),
    ],
  ),
  PakaianCategory(
    namaKategori: "Cardigan",
    daftarBahan: [
      BahanModel(nama: "Katun"),
      BahanModel(nama: "Linen"),
      BahanModel(nama: "Wolvis"),
      BahanModel(nama: "Tenun"),
      BahanModel(nama: "Rajut"),
      BahanModel(nama: "Chiffon"),
      BahanModel(nama: "Hycon"),
    ],
  ),
  PakaianCategory(
    namaKategori: "Celana",
    daftarBahan: [
      BahanModel(nama: "Denim"),
      BahanModel(nama: "Katun"),
      BahanModel(nama: "Drill"),
      BahanModel(nama: "Linen"),
      BahanModel(nama: "Polyester"),
      BahanModel(nama: "Spandex"),
      BahanModel(nama: "Twill"),
      BahanModel(nama: "Woll"),
      BahanModel(nama: "Rayon"),
      BahanModel(nama: "Nilon"),
    ],
  ),
  // ... Tambahkan kategori lain (Tshirt, Gaun, Kemeja, Batik, Jaket) dengan cara yang sama
];
