import 'package:flutter/material.dart';
import 'package:laundry_service_app/utils/LSImages.dart';

// Model Bahan (Anak)
class BahanModel {
  String nama;
  int harga; // Harga per pcs
  int jumlah; // Counter
  String imagePath; // Icon visual
  String kategori; // Kategori pakaian (induk)

  BahanModel(
      {required this.nama,
      this.harga = 1000000,
      this.imagePath = tes,
      this.kategori = "",
      this.jumlah = 0});
      
}

// 2. Model untuk Kategori Pakaian (Induk)
class PakaianCategory {
  String namaKategori;
  List<BahanModel> daftarBahan;

  PakaianCategory({required this.namaKategori, required this.daftarBahan});

  // Helper: Hitung total barang yang dipilih di kategori ini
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
