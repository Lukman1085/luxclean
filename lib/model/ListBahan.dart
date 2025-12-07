import 'package:flutter/material.dart';
import 'package:laundry_service_app/utils/LSImages.dart';
import 'package:laundry_service_app/store/OrderStore.dart';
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

List<PakaianCategory> dataLaundry = [
  // --- KATEGORI JAKET ---
  PakaianCategory(
    namaKategori: "Jaket",
    daftarBahan: [
      BahanModel(
        nama: "Kulit",
        harga: 45000,
        imagePath: "images/luxclean_service_assets/jaket-kulit.png",
        desc:
            "menggunakan pembersih khusus bahan kulit (surface clean) lalu dilakukan conditioning untuk mencegah retak.",
      ),
      BahanModel(
        nama: "Denim",
        harga: 35000,
        imagePath: "images/luxclean_service_assets/jaket-denim.png",
        desc:
            "Pencucian dengan metode wet cleaning serta jaket dibalik sebelum dicuci untuk melindungi warna asli.",
      ),
      BahanModel(
        nama: "Fleece",
        harga: 30000,
        imagePath: "images/luxclean_service_assets/jaket-fleece.png",
        desc: "Menggunakan metode wet cleaning dan penjemuran air dry.",
      ),
      BahanModel(
        nama: "Parasut",
        harga: 30000,
        imagePath: "images/luxclean_service_assets/jaket-parasut.png",
        desc: "Menggunakan metode wet cleaning dan penjemuran air dry.",
      ),
    ],
  ),

  // --- KATEGORI GAUN ---
  PakaianCategory(
    namaKategori: "Gaun",
    daftarBahan: [
      BahanModel(
        nama: "Silk",
        harga: 75000,
        imagePath: "images/luxclean_service_assets/gaun-silksutra.png",
        desc:
            "Pencucian menggunakan metode dry cleaning untuk menjaga kilau dan tekstur kain",
      ),
      BahanModel(
        nama: "Chiffon",
        harga: 60000,
        imagePath: "images/luxclean_service_assets/gaun-chiffon.png",
        desc:
            "Pencucian menggunakan metode dry cleaning untuk mempertahankan bentuk dan mencegah kusut parah",
      ),
      BahanModel(
        nama: "Lace",
        harga: 70000,
        imagePath: "images/luxclean_service_assets/gaun-lace.png",
        desc:
            "Pencucian menggunakan metode dry cleaning/hand wash. Gaun dimasukkan ke kantong jaring agar tidak tersangkut.",
      ),
      BahanModel(
        nama: "Mikado",
        harga: 80000,
        imagePath: "images/luxclean_service_assets/gaun-mikado.png",
        desc:
            "Pencucian menggunakan metode dry cleaning untuk menjaga kekakuan dan bentuk gaun.",
      ),
      BahanModel(
        nama: "Polyester",
        harga: 45000,
        imagePath: "images/luxclean_service_assets/gaun-polyester.png",
        desc: "Pencucian menggunakan metode wet cleaning atau dry cleaning.",
      ),
      BahanModel(
        nama: "Tulle",
        harga: 55000,
        imagePath: "images/luxclean_service_assets/gaun-tulle.png",
        desc: "Pencucian menggunakan metode hand wash.",
      ),
      BahanModel(
        nama: "Beludru",
        harga: 85000,
        imagePath: "images/luxclean_service_assets/gaun-beludru.png",
        desc:
            "Pencucian menggunakan metode dry cleaning dan penyetrikaan menggunakan steaming vertikal.",
      ),
    ],
  ),

  // --- KATEGORI CARDIGAN ---
  // (Deskripsi kosong di dokumen, saya beri strip "-")
  PakaianCategory(
    namaKategori: "Cardigan",
    daftarBahan: [
      BahanModel(
          nama: "Katun",
          harga: 25000,
          imagePath: "images/luxclean_service_assets/cardigan-katun.png",
          desc:
              "Pencucian menggunakan metode wet cleaning/hand wash dan pengeringan menggunakan lay flat untuk mencegah peregangan."),
      BahanModel(
          nama: "Linen",
          harga: 30000,
          imagePath: "images/luxclean_service_assets/cardigan-linen.png",
          desc:
              "Pencucian menggunakan metode wet cleaning/hand wash. setelah kering dilakukan pressing dengan suhu tinggi untuk menghilangkan kusut."),
      BahanModel(
          nama: "Wolvis",
          harga: 25000,
          imagePath: "images/luxclean_service_assets/cardigan-wolfis.png",
          desc: "Pencucian menggunakan metode dry cleaning/hand wash."),
      BahanModel(
          nama: "Tenun",
          harga: 40000,
          imagePath: "images/luxclean_service_assets/cardigan-tenun.png",
          desc: "pencucian menggunakan metode hand wash untuk mencegah luntur"),
      BahanModel(
          nama: "Rajut",
          harga: 30000,
          imagePath:
              "/Users/andilukman/Desktop/My_Projects/Flutter/luxclean/images/luxclean_service_assets/cardigan-rajut.png",
          desc: "pencucian menggunakan metode hand wash"),
      BahanModel(
          nama: "Chiffon",
          harga: 25000,
          imagePath: "images/luxclean_service_assets/cardigan-chiffon.png",
          desc: "pencucian menggunakan metode dry cleaning/hand wash"),
      BahanModel(
          nama: "Hycon",
          harga: 25000,
          imagePath: "images/luxclean_service_assets/cardigan-hycon.png",
          desc: "pencucian menggunakan metode dry cleaning/hand wash"),
    ],
  ),

  // --- KATEGORI CELANA ---
  PakaianCategory(
    namaKategori: "Celana",
    daftarBahan: [
      BahanModel(
        nama: "Denim",
        harga: 25000,
        imagePath: "images/luxclean_service_assets/celana-denim.png",
        desc:
            "Pencucian menggunakan metode wet cleaning dan dibalik (luar ke dalam) agar meminimalisir pemudaran warna.",
      ),
      BahanModel(
        nama: "Katun",
        harga: 20000,
        imagePath: "images/luxclean_service_assets/celana-katun.png",
        desc:
            "Pencucian menggunakan metode wet cleaning. Untuk noda berat dilakukan pre-treatment.",
      ),
      BahanModel(
        nama: "Drill",
        harga: 22000,
        imagePath: "images/luxclean_service_assets/celana-drill.png",
        desc: "Pencucian standar. [cite: 25]",
      ),
      BahanModel(
        nama: "Linen",
        harga: 25000,
        imagePath: "images/luxclean_service_assets/celana-linen.png",
        desc: "Pencucian menggunakan metode wet cleaning.",
      ),
      BahanModel(
        nama: "Polyester",
        harga: 20000,
        imagePath: "images/luxclean_service_assets/celana-polyester.png",
        desc: "Pencucian menggunakan metode wet cleaning.",
      ),
      BahanModel(
        nama: "Spandex",
        harga: 20000,
        imagePath: "images/luxclean_service_assets/celana-spandex.png",
        desc: "Pencucian menggunakan metode wet cleaning.",
      ),
      BahanModel(
        nama: "Twill",
        harga: 22000,
        imagePath: "images/luxclean_service_assets/celana-twill.png",
        desc: "Pencucian menggunakan metode wet cleaning.",
      ),
      BahanModel(
        nama: "Wol",
        harga: 35000,
        imagePath: "images/luxclean_service_assets/celana-wol.png",
        desc:
            "Pencucian menggunakan metode dry cleaning untuk mencegah penyusutan dan menjaga bentuk lipatan celana.",
      ),
      BahanModel(
        nama: "Rayon",
        harga: 40000,
        imagePath: "images/luxclean_service_assets/celana-rayon.png",
        desc: "Pencucian menggunakan metode wet cleaning/hand wash.",
      ),
      BahanModel(
        nama: "Nilon",
        harga: 22000,
        imagePath: "images/luxclean_service_assets/celana-nilon.png",
        desc: "Pencucian menggunakan metode wet cleaning.",
      ),
    ],
  ),

  // --- KATEGORI T-SHIRT ---
  PakaianCategory(
    namaKategori: "T-Shirt",
    daftarBahan: [
      BahanModel(
        nama: "Katun",
        harga: 15000,
        imagePath: "images/luxclean_service_assets/tshirt-katun.png",
        desc:
            "Pencucian menggunakan metode wet cleaning dan penjemuran air dry.",
      ),
      BahanModel(
        nama: "Microfiber",
        harga: 15000,
        imagePath: "images/luxclean_service_assets/tshirt-microfiber.png",
        desc:
            "Pencucian menggunakan metode wet cleaning dan penjemuran air dry.",
      ),
      BahanModel(
        nama: "CVC",
        harga: 15000,
        imagePath: "images/luxclean_service_assets/tshirt-cvc.png",
        desc:
            "Pencucian menggunakan metode wet cleaning dan penjemuran air dry.",
      ),
      BahanModel(
        nama: "Tetra Cotton",
        harga: 18000,
        imagePath: "images/luxclean_service_assets/tshirt-tetracotton.png",
        desc:
            "Pencucian menggunakan metode wet cleaning dan penjemuran air dry.",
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
        imagePath: "images/luxclean_service_assets/kemeja-satincotton.png",
        desc:
            "Pencucian menggunakan metode wet cleaning dan pre-treatment di kerah.",
      ),
      BahanModel(
        nama: "Linen",
        harga: 30000,
        imagePath: "images/luxclean_service_assets/kemeja-linen.png",
        desc:
            "Pencucian menggunakan metode wet cleaning dan pre-treatment di kerah.",
      ),
      BahanModel(
        nama: "Sutra",
        harga: 50000,
        imagePath: "images/luxclean_service_assets/kemeja-sutra.png",
        desc: "Pencucian menggunakan metode dry cleaning atau hand wash.",
      ),
      BahanModel(
        nama: "Katun Combed",
        harga: 25000,
        imagePath: "images/luxclean_service_assets/kemeja-katuncombed.png",
        desc:
            "Pencucian menggunakan metode wet cleaning dan pre-treatment di kerah.",
      ),
      BahanModel(
        nama: "Flannel",
        harga: 28000,
        imagePath: "images/luxclean_service_assets/kemeja-flannel.png",
        desc: "Pencucian menggunakan metode wet cleaning.",
      ),
      BahanModel(
        nama: "Rayon",
        harga: 25000,
        imagePath: "images/luxclean_service_assets/kemeja-rayon.png",
        desc: "Pencucian menggunakan metode wet cleaning.",
      ),
      BahanModel(
        nama: "Polyester",
        harga: 25000,
        imagePath: "images/luxclean_service_assets/kemeja-polyester.png",
        desc: "Pencucian menggunakan metode wet cleaning.",
      ),
    ],
  ),

  // --- KATEGORI BATIK ---
  PakaianCategory(
    namaKategori: "Batik",
    daftarBahan: [
      BahanModel(
        nama: "Katun",
        harga: 35000,
        imagePath: "images/luxclean_service_assets/batik-katun.png",
        desc:
            "Pencucian dilakukan dengan metode hand wash menggunakan lerak atau deterjen khusus batik.",
      ),
      BahanModel(
        nama: "Dobby",
        harga: 35000,
        imagePath: "images/luxclean_service_assets/batik-dobby.png",
        desc:
            "Pencucian dilakukan dengan metode hand wash menggunakan lerak atau deterjen khusus batik.",
      ),
      BahanModel(
        nama: "Rayon",
        harga: 35000,
        imagePath: "images/luxclean_service_assets/batik-rayon.png",
        desc:
            "Pencucian dilakukan dengan metode hand wash menggunakan lerak atau deterjen khusus batik.",
      ),
      BahanModel(
        nama: "Sutra",
        harga: 60000,
        imagePath: "images/luxclean_service_assets/batik-sutra.png",
        desc:
            "Pencucian menggunakan metode dry clean untuk menghindari luntur.",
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
        imagePath: "images/luxclean_service_assets/sepatu-basiccleaning.png",
        desc:
            "Untuk semua jenis bahan. Pembersihan standar harian/mingguan untuk debu dan kotoran ringan.",
      ),
      BahanModel(
        nama: "Deep Cleaning",
        harga: 70000,
        imagePath: "images/luxclean_service_assets/sepatu-deepcleaning.png",
        desc:
            "Untuk sepatu sangat kotor atau noda membandel. Pembersihan mendalam.",
      ),
      BahanModel(
        nama: "Repaint",
        harga: 100000,
        imagePath: "images/luxclean_service_assets/sepatu-repaint.png",
        desc:
            "Pewarnaan ulang untuk sepatu pudar, terkelupas, atau midsole kusam.",
      ),
      BahanModel(
        nama: "Unyellowing",
        harga: 60000,
        imagePath: "images/luxclean_service_assets/sepatu-unyellowing.png",
        desc:
            "Penghilangan noda kuning akibat oksidasi pada sol putih/transparan.",
      ),
      BahanModel(
        nama: "Leather Care",
        harga: 55000,
        imagePath: "images/luxclean_service_assets/sepatu-leathercare.png",
        desc:
            "Untuk kulit alami. Meliputi pembersihan, conditioning, dan polishing untuk mencegah retak.",
      ),
      BahanModel(
        nama: "Waterproofing",
        harga: 40000,
        imagePath: "images/luxclean_service_assets/sepatu-waterproofing.png",
        desc:
            "Pelapisan pelindung air. Cocok untuk Suede, Nubuck, Kanvas, Knit, Gore-Tex. Pelapisan pelindung air untuk bahan yang mudah menyerap cairan.",
      ),
      BahanModel(
        nama: "Spotting",
        harga: 40000,
        imagePath: "images/luxclean_service_assets/sepatu-spotting.png",
        desc:
            "Untuk semua jenis bahan. Penghilangan noda spesifik (minyak, tinta, jamur, makanan) yang tidak bisa hilang dengan pembersihan biasa.",
      ),
      BahanModel(
        nama: "Sole Protect",
        harga: 40000,
        imagePath: "images/luxclean_service_assets/sepatu-soleprotect.png",
        desc:
            "Untuk semua sole.  Pemasangan lapisan pelindung transparan di bawah sol luar (outsole) untuk mencegah keausan sol asli.",
      ),
    ],
  ),
];
