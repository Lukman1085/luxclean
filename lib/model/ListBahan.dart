import 'package:flutter/material.dart';
import 'package:laundry_service_app/utils/LSImages.dart';

// 1. Model Bahan (Anak)
class BahanModel {
  String nama;
  int harga;
  String imagePath; // Bisa ganti String asset path
  int jumlah;
  String kategori;
  String desc; 

  BahanModel({
    required this.nama,
    required this.harga,
    required this.imagePath,
    this.jumlah = 0,
    this.kategori = "",
    this.desc = "", // Default kosong
  });

  // Update toMap
  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'harga': harga,
      'imagePath': imagePath,
      'kategori': kategori,
      'desc': desc, // Jangan lupa disimpan
    };
  }

  // Update fromMap
  factory BahanModel.fromMap(Map<String, dynamic> map) {
    return BahanModel(
      nama: map['nama'] ?? '',
      harga: map['harga'] ?? 0,
      imagePath: map['imagePath'] ?? '',
      kategori: map['kategori'] ?? '',
      desc: map['desc'] ?? '', // Ambil dari map
      jumlah: 0,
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

// Gunakan path gambar dummy dulu atau sesuaikan dengan asetmu
const String _iconPath = "assets/images/img_bahan_pakaian/tes.png"; 

List<PakaianCategory> dataLaundry = [
  // --- KATEGORI JAKET ---
  PakaianCategory(
    namaKategori: "Jaket",
    daftarBahan: [
      BahanModel(
        nama: "Kulit (Leather)",
        harga: 45000, 
        imagePath: _iconPath,
        desc: "Menggunakan pembersih khusus bahan kulit (surface clean) lalu dilakukan conditioning untuk mencegah retak. [cite: 2]",
      ),
      BahanModel(
        nama: "Denim",
        harga: 35000,
        imagePath: _iconPath,
        desc: "Pencucian dengan metode wet cleaning serta jaket dibalik sebelum dicuci untuk melindungi warna asli. [cite: 3]",
      ),
      BahanModel(
        nama: "Fleece",
        harga: 30000,
        imagePath: _iconPath,
        desc: "Menggunakan metode wet cleaning dan penjemuran air dry. [cite: 5]",
      ),
      BahanModel(
        nama: "Parasut",
        harga: 30000,
        imagePath: _iconPath,
        desc: "Menggunakan metode wet cleaning dan penjemuran air dry. [cite: 5]",
      ),
    ],
  ),

  // --- KATEGORI GAUN ---
  PakaianCategory(
    namaKategori: "Gaun",
    daftarBahan: [
      BahanModel(
        nama: "Katun",
        harga: 40000,
        imagePath: _iconPath,
        desc: "Menggunakan metode wet cleaning dan penjemuran air dry. [cite: 5]",
      ),
      BahanModel(
        nama: "Silk / Sutra",
        harga: 75000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode dry cleaning untuk menjaga kilau dan tekstur kain. [cite: 6]",
      ),
      BahanModel(
        nama: "Chiffon",
        harga: 60000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode dry cleaning untuk mempertahankan bentuk dan mencegah kusut parah. [cite: 7]",
      ),
      BahanModel(
        nama: "Lace / Renda",
        harga: 70000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode dry cleaning/hand wash. Gaun dimasukkan ke kantong jaring agar tidak tersangkut. [cite: 8]",
      ),
      BahanModel(
        nama: "Mikado",
        harga: 80000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode dry cleaning untuk menjaga kekakuan dan bentuk gaun. [cite: 9]",
      ),
      BahanModel(
        nama: "Polyester",
        harga: 45000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning atau dry cleaning. [cite: 10]",
      ),
      BahanModel(
        nama: "Tulle",
        harga: 55000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode hand wash. [cite: 11]",
      ),
      BahanModel(
        nama: "Beludru (Velvet)",
        harga: 85000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode dry cleaning dan penyetrikaan menggunakan steaming vertikal. [cite: 12]",
      ),
    ],
  ),

  // --- KATEGORI CARDIGAN ---
  // (Deskripsi kosong di dokumen, saya beri strip "-")
  PakaianCategory(
    namaKategori: "Cardigan",
    daftarBahan: [
      BahanModel(nama: "Katun", harga: 25000, imagePath: _iconPath, desc: "- [cite: 14]"),
      BahanModel(nama: "Linen", harga: 30000, imagePath: _iconPath, desc: "- [cite: 15]"),
      BahanModel(nama: "Wolvis", harga: 25000, imagePath: _iconPath, desc: "- [cite: 16]"),
      BahanModel(nama: "Tenun", harga: 40000, imagePath: _iconPath, desc: "- [cite: 17]"),
      BahanModel(nama: "Rajut", harga: 30000, imagePath: _iconPath, desc: "- [cite: 18]"),
      BahanModel(nama: "Chiffon", harga: 25000, imagePath: _iconPath, desc: "- [cite: 19]"),
      BahanModel(nama: "Hycon", harga: 25000, imagePath: _iconPath, desc: "- [cite: 20]"),
    ],
  ),

  // --- KATEGORI CELANA ---
  PakaianCategory(
    namaKategori: "Celana",
    daftarBahan: [
      BahanModel(
        nama: "Denim / Jeans",
        harga: 25000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning dan dibalik (luar ke dalam) agar meminimalisir pemudaran warna. [cite: 22]",
      ),
      BahanModel(
        nama: "Katun",
        harga: 20000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning. Untuk noda berat dilakukan pre-treatment. [cite: 23, 24]",
      ),
      BahanModel(
        nama: "Drill",
        harga: 22000,
        imagePath: _iconPath,
        desc: "Pencucian standar. [cite: 25]",
      ),
      BahanModel(
        nama: "Linen",
        harga: 25000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning. [cite: 26]",
      ),
      BahanModel(
        nama: "Polyester / Spandex",
        harga: 20000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning. [cite: 27]",
      ),
      BahanModel(
        nama: "Twill",
        harga: 22000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning. [cite: 28]",
      ),
      BahanModel(
        nama: "Wol",
        harga: 35000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode dry cleaning untuk mencegah penyusutan dan menjaga bentuk lipatan celana. [cite: 29]",
      ),
    ],
  ),

  // --- KATEGORI T-SHIRT ---
  PakaianCategory(
    namaKategori: "T-Shirt",
    daftarBahan: [
      BahanModel(
        nama: "Rayon",
        harga: 15000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning atau hand wash. [cite: 31]",
      ),
      BahanModel(
        nama: "Katun / Microfiber / CVC",
        harga: 15000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning dan penjemuran air dry. [cite: 32]",
      ),
      BahanModel(
        nama: "Tetra Cotton",
        harga: 18000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning dan penjemuran air dry. [cite: 33]",
      ),
    ],
  ),

  // --- KATEGORI KEMEJA ---
  PakaianCategory(
    namaKategori: "Kemeja",
    daftarBahan: [
      BahanModel(
        nama: "Satin Cotton",
        harga: 30000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning dan pre-treatment di kerah. [cite: 35]",
      ),
      BahanModel(
        nama: "Linen",
        harga: 30000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning dan pre-treatment di kerah. [cite: 36]",
      ),
      BahanModel(
        nama: "Sutra",
        harga: 50000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode dry cleaning atau hand wash. [cite: 36]",
      ),
      BahanModel(
        nama: "Katun Combed",
        harga: 25000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning dan pre-treatment di kerah. [cite: 36]",
      ),
      BahanModel(
        nama: "Flannel",
        harga: 28000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning. [cite: 37]",
      ),
      BahanModel(
        nama: "Rayon / Polyester",
        harga: 25000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode wet cleaning. [cite: 39]",
      ),
    ],
  ),

  // --- KATEGORI BATIK ---
  PakaianCategory(
    namaKategori: "Batik",
    daftarBahan: [
      BahanModel(
        nama: "Katun / Dobby / Rayon",
        harga: 35000,
        imagePath: _iconPath,
        desc: "Pencucian dilakukan dengan metode hand wash menggunakan lerak atau deterjen khusus batik. [cite: 40, 41, 42]",
      ),
      BahanModel(
        nama: "Sutra",
        harga: 60000,
        imagePath: _iconPath,
        desc: "Pencucian menggunakan metode dry clean untuk menghindari luntur. [cite: 43]",
      ),
    ],
  ),

  // --- KATEGORI SEPATU ---
  PakaianCategory(
    namaKategori: "Sepatu",
    daftarBahan: [
      BahanModel(
        nama: "Basic Cleaning",
        harga: 40000,
        imagePath: _iconPath,
        desc: "Untuk semua jenis bahan. Pembersihan standar harian/mingguan untuk debu dan kotoran ringan. [cite: 45]",
      ),
      BahanModel(
        nama: "Deep Cleaning",
        harga: 70000,
        imagePath: _iconPath,
        desc: "Untuk sepatu sangat kotor atau noda membandel. Pembersihan mendalam. [cite: 46]",
      ),
      BahanModel(
        nama: "Repaint (Kulit/Canvas/Midsole)",
        harga: 100000,
        imagePath: _iconPath,
        desc: "Pewarnaan ulang untuk sepatu pudar, terkelupas, atau midsole kusam. [cite: 46, 47]",
      ),
      BahanModel(
        nama: "Unyellowing (Karet/Sintetis)",
        harga: 60000,
        imagePath: _iconPath,
        desc: "Penghilangan noda kuning akibat oksidasi pada sol putih/transparan. [cite: 48]",
      ),
      BahanModel(
        nama: "Leather Care",
        harga: 55000,
        imagePath: _iconPath,
        desc: "Untuk kulit alami. Meliputi pembersihan, conditioning, dan polishing untuk mencegah retak. [cite: 49, 50]",
      ),
      BahanModel(
        nama: "Waterproofing",
        harga: 40000,
        imagePath: _iconPath,
        desc: "Pelapisan pelindung air. Cocok untuk Suede, Nubuck, Kanvas, Knit, Gore-Tex. [cite: 51]",
      ),
    ],
  ),
];