import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:nb_utils/nb_utils.dart';

// IMPORT FILE-FILE PENTING
import 'package:laundry_service_app/main.dart'; 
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

  // Helper: Hitung Total Bayar
  int hitungTotalBayar() {
    int total = 0;
    for (var item in orderStore.keranjang) {
      total += (item.harga * item.jumlah);
    }
    return total;
  }

  // --- LOGIC KELUAR / BACK DENGAN KONFIRMASI (KHUSUS TOMBOL APPBAR) ---
  void _handleBackNavigation() {
    // 1. Cek apakah keranjang kosong?
    if (orderStore.keranjang.isEmpty) {
      // Jika kosong, langsung eksekusi kembali
      _goBack(); 
    } else {
      // 2. Jika ada isinya, tampilkan Modal Konfirmasi
      showConfirmDialogCustom(
        context,
        title: "Batalkan Pesanan?",
        subTitle: "Item di keranjang akan dihapus jika Anda keluar.",
        positiveText: "Ya, Keluar",
        negativeText: "Batal",
        dialogType: DialogType.DELETE,
        primaryColor: Colors.red,
        onAccept: (c) {
          // A. Kosongkan keranjang karena user membatalkan
          orderStore.keranjang.clear();
          
          // B. Panggil fungsi kembali
          _goBack();
        },
      );
    }
  }

  // Fungsi Eksekusi Kembali (Navigasi Cerdas)
  void _goBack() {
    // Cek apakah halaman ini dibuka sebagai tumpukan (push) atau tab
    if (Navigator.canPop(context)) {
      finish(context); // Tutup halaman ini (kembali ke layar sebelumnya)
    } else {
      // Jika ini adalah Tab, cari Parent dan pindah ke Tab Beranda (0)
      final mainScreenState = context.findAncestorStateOfType<OnBoardingScreenState>();
      if (mainScreenState != null) {
        mainScreenState.changeTab(0); 
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // KITA HAPUS PopScope DISINI KARENA SUDAH ADA DI OnBoardingScreen (Parent)
    // Agar tidak terjadi double handling
    return SafeArea(
      child: Scaffold(
        backgroundColor: context.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text("Order Laundry",
              style: boldTextStyle(size: 18, color: LSColorPrimary)),
          elevation: 0,
          backgroundColor: transparentColor,
          centerTitle: true,
          leadingWidth: 80, 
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
                  // 2. Panggil fungsi konfirmasi saat tombol AppBar ditekan
                  _handleBackNavigation();
                },
              ),
            ),
          ),
        ),

        // STREAM BUILDER (Logic Menu Tetap Sama)
        body: StreamBuilder<List<PakaianCategory>>(
          stream: _repo.getMenuStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text("Menu belum tersedia"));
            }

            List<PakaianCategory> dataReal = snapshot.data!;

            return ListView.builder(
              padding: EdgeInsets.only(bottom: 100), // Ruang untuk BottomSheet
              itemCount: dataReal.length,
              itemBuilder: (context, indexCat) {
                final kategori = dataReal[indexCat];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                      child: Text(
                        kategori.namaKategori,
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                    SizedBox(
                      height: 260,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        itemCount: kategori.daftarBahan.length,
                        itemBuilder: (context, indexItem) {
                          final bahan = kategori.daftarBahan[indexItem];

                          return Observer(builder: (_) {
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
                                      bahan.imagePath,
                                      height: 170,
                                      width: 170,
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) {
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
                                      },
                                    ),
                                  ),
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
                                  Container(
                                    padding: EdgeInsets.only(bottom: 5),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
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
                                        Text(
                                          "$jumlahDiKeranjang",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            orderStore.tambahItem(bahan,
                                                kategori.namaKategori);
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
          },
        ),

        // BOTTOM SHEET (TOTAL & TOMBOL LANJUT)
        bottomSheet: Observer(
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
                      Text(
                        formatRupiah(hitungTotalBayar()),
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: LSColorPrimary),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: LSColorPrimary,
                        padding: EdgeInsets.symmetric(
                            horizontal: 30, vertical: 12)),
                    onPressed: orderStore.keranjang.isNotEmpty
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CheckoutScreen(
                                  itemsTerpilih:
                                      orderStore.keranjang.toList(),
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
          },
        ),
      ),
    );
  }
}