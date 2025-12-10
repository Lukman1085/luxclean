import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:nb_utils/nb_utils.dart';

// IMPORT FILE-FILE PENTING
import 'package:laundry_service_app/main.dart'; // <--- PENTING: Agar 'orderStore' terpanggil
import 'package:laundry_service_app/model/ListBahan.dart';
import 'package:laundry_service_app/screens/CheckoutScreen.dart';
import '../services/LaundryRepository.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';

class OrderFragment extends StatefulWidget {
  final bool? enableAppbar;

  OrderFragment({this.enableAppbar = false});

  @override
  State<OrderFragment> createState() => _OrderFragmentState();
}

class _OrderFragmentState extends State<OrderFragment> {
  // Service Repository Firebase
  final LaundryRepository _repo = LaundryRepository();

  // Helper: Format Rupiah Sederhana
  String formatRupiah(int price) {
    return "Rp ${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
  }

  // Helper: Hitung Total Harga dari KERANJANG (MobX), bukan dari Menu
  int hitungTotalBayar() {
    int total = 0;
    // Loop barang yang ada di Store/Keranjang
    for (var item in orderStore.keranjang) {
      total += (item.harga * item.jumlah);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
            title: Text("Order Laundry",
                style: boldTextStyle(size: 18, color: LSColorPrimary)),
            elevation: 0,
            backgroundColor: transparentColor,
            centerTitle: true,
            leading: Padding(
              padding: const EdgeInsets.only(top: 8.0, bottom: 8.0), 
              child: Container(
                decoration: BoxDecoration(
                  color: LSColorPrimary,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.arrow_back, color: white, size: 20),
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      finish(context);
                    } else {
                      final mainScreenState = context.findAncestorStateOfType<OnBoardingScreenState>();
                      mainScreenState?.changeTab(0);
                    }
                  },
                ),
              ),
            ),
          ),
        backgroundColor: context.scaffoldBackgroundColor,

        // STREAM BUILDER (Mengambil Data Menu dari Firebase)
        body: StreamBuilder<List<PakaianCategory>>(
            stream: _repo.getMenuStream(),
            builder: (context, snapshot) {
              // <-- Perbaikan nama variable jadi 'snapshot'

              // 1. KONDISI LOADING
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              // 2. KONDISI ERROR
              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              }

              // 3. KONDISI KOSONG
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text("Menu belum tersedia"));
              }

              // 4. DATA SIAP
              List<PakaianCategory> dataReal = snapshot.data!;

              return ListView.builder(
                padding:
                    EdgeInsets.only(bottom: 100), // Ruang untuk tombol bawah
                itemCount: dataReal.length,
                itemBuilder: (context, indexCat) {
                  // Ambil Kategori dari Data Firebase (Bukan dataLaundry dummy)
                  final kategori = dataReal[indexCat];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // JUDUL KATEGORI
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                        child: Text(
                          kategori.namaKategori,
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),

                      // LIST HORIZONTAL ITEM
                      SizedBox(
                        height: 260,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          itemCount: kategori.daftarBahan.length,
                          itemBuilder: (context, indexItem) {
                            // Ambil Item Bahan (Data Mentah dari Firebase)
                            final bahan = kategori.daftarBahan[indexItem];

                            // KARTU ITEM
                            // Bungkus dengan Observer untuk memantau border/jumlah
                            return Observer(builder: (_) {
                              // Cek jumlah realtime di keranjang Store
                              int jumlahDiKeranjang = orderStore.cekJumlah(
                                  bahan.nama, kategori.namaKategori);

                              return Container(
                                width: 160,
                                margin: EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 5),
                                decoration: BoxDecoration(
                                  color: context.cardColor,
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                        offset: Offset(0, 2))
                                  ],
                                  // Border biru jika ada di keranjang
                                  border: jumlahDiKeranjang > 0
                                      ? Border.all(color: Colors.blue, width: 2)
                                      : null,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // GAMBAR
                                    Container(
                                      child: Image.asset(
                                        // Pastikan imagePath dari Firebase valid
                                        bahan.imagePath,
                                        height:
                                            170, // Perkecil sedikit biar muat
                                        width: 170,
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          // 1. Print error ke terminal biar kita bisa baca
                                          print(
                                              "❌ Gagal load gambar: ${bahan.imagePath}");
                                          print("Penyebab: $error");

                                          // 2. Tampilkan Icon Rusak di Layar sebagai ganti gambar
                                          return Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.broken_image,
                                                  color: Colors.red, size: 30),
                                              Text("404",
                                                  style: TextStyle(
                                                      fontSize: 10,
                                                      color: Colors.red)),
                                            ],
                                          );
                                        }, // Jaga-jaga gambar error
                                      ),
                                    ),

                                    // NAMA & HARGA
                                    Text(
                                      bahan.nama,
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                      textAlign: TextAlign.center,
                                    ),
                                    Text(
                                      formatRupiah(bahan.harga),
                                      style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 13),
                                    ),

                                    Spacer(),

                                    // TOMBOL COUNTER (+ -)
                                    Container(
                                      padding: EdgeInsets.only(bottom: 5),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          // TOMBOL KURANG
                                          InkWell(
                                            onTap: () {
                                              orderStore.kurangItem(bahan.nama,
                                                  kategori.namaKategori);
                                            },
                                            child: Icon(Icons.remove_circle,
                                                color: jumlahDiKeranjang > 0
                                                    ? Colors.red
                                                    : Colors.grey),
                                          ),

                                          // ANGKA
                                          Text(
                                            "$jumlahDiKeranjang",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18),
                                          ),

                                          // TOMBOL TAMBAH
                                          InkWell(
                                            onTap: () {
                                              // Kirim 'bahan' dan nama kategori ke Store
                                              orderStore.tambahItem(
                                                  bahan, kategori.namaKategori);
                                            },
                                            child: Icon(Icons.add_circle,
                                                color: Colors.green),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              );
                            });
                          },
                        ),
                      ),
                    ],
                  );
                },
              );
            }),

        // BOTTOM SHEET (TOTAL & TOMBOL LANJUT)
        bottomSheet:
            Observer(// Bungkus dengan Observer agar total harga update otomatis
                builder: (_) {
          return Container(
            color: context.scaffoldBackgroundColor,
            padding: EdgeInsets.all(15),
            height: 80,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Total Estimasi",
                        style: TextStyle(color: Colors.grey)),
                    // Hitung total dari keranjang Store
                    Text(
                      formatRupiah(hitungTotalBayar()),
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent),
                    ),
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding:
                          EdgeInsets.symmetric(horizontal: 30, vertical: 12)),
                  onPressed: orderStore.keranjang.isNotEmpty
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CheckoutScreen(
                                itemsTerpilih: orderStore.keranjang.toList(),
                              ),
                            ),
                          );
                        }
                      : () {
                          showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: Text('Pilih Minimal 1 Item'),
                                  content: Text(
                                      'Silakan pilih minimal 1 item sebelum melanjutkan.'),
                                  actions: [
                                    TextButton(
                                      child: Text('OK'),
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                    ),
                                  ],
                                );
                              });
                        },
                  child: Text("Lanjut (${orderStore.keranjang.length})",
                      style: TextStyle(color: Colors.white)),
                )
              ],
            ),
          );
        }),
      ),
    );
  }
}
