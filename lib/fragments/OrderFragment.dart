import 'package:flutter/material.dart';
import 'package:laundry_service_app/utils/LSContstants.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:laundry_service_app/model/ListBahan.dart';
import 'package:laundry_service_app/model/ListBahan.dart';
import 'package:popover/popover.dart';
import 'package:laundry_service_app/screens/CheckoutScreen.dart';

class OrderFragment extends StatefulWidget {
  final bool? enableAppbar;

  OrderFragment({this.enableAppbar = false});

  @override
  State<OrderFragment> createState() => _OrderFragmentState();
}

class _OrderFragmentState extends State<OrderFragment> {
  // Helper: Format Rupiah Sederhana
  String formatRupiah(int price) {
    return "Rp ${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
  }

  // Helper: Hitung Total Harga Keranjang
  int hitungTotalBayar() {
    int total = 0;
    for (var cat in dataLaundry) {
      for (var item in cat.daftarBahan) {
        total += (item.harga * item.jumlah);
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: appBarWidget(
          'Order Laundry',
          center: true,
          showBack: false,
          color: context.cardColor,
        ),
        backgroundColor: context.scaffoldBackgroundColor,
        body: ListView.builder(
          padding: EdgeInsets.only(bottom: 100), // Ruang untuk tombol bawah
          itemCount: dataLaundry.length,
          itemBuilder: (context, indexCat) {
            final kategori = dataLaundry[indexCat];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. JUDUL KATEGORI
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                  child: Text(
                    kategori.namaKategori,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // 2. LIST HORIZONTAL (Wadah Kartu)
                SizedBox(
                  height: 260, // TINGGI HARUS DIATUR AGAR TIDAK ERROR
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal, // Scroll ke samping
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    itemCount: kategori.daftarBahan.length,
                    itemBuilder: (context, indexItem) {
                      final bahan = kategori.daftarBahan[indexItem];

                      // Desain Kartu Item
                      return Container(
                        width: 160, // Lebar setiap kartu
                        margin:
                            EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                        decoration: BoxDecoration(
                          color: context.cardColor,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2))
                          ],
                          // Jika dipilih, border jadi biru
                          border: bahan.jumlah > 0
                              ? Border.all(color: Colors.blue, width: 2)
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: EdgeInsets.all(15),
                              // Gunakan Image.asset
                              child: Image.asset(
                                bahan.imagePath,
                                height: 100,
                                width: 100,
                                fit:
                                    BoxFit.contain, // Agar gambar pas di tengah
                              ),
                            ),

                            SizedBox(height: 10),

                            // B. Nama Bahan
                            Text(
                              bahan.nama,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            // C. Harga
                            Text(
                              formatRupiah(bahan.harga),
                              style: TextStyle(
                                  color: Colors.grey[600], fontSize: 13),
                            ),

                            // D. Counter (+ - Angka)
                            Container(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  // Tombol Kurang
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        if (bahan.jumlah > 0) bahan.jumlah--;
                                      });
                                    },
                                    child: Icon(Icons.remove_circle,
                                        color: bahan.jumlah > 0
                                            ? Colors.red
                                            : Colors.grey),
                                  ),

                                  // Angka Jumlah
                                  Text(
                                    "${bahan.jumlah}",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18),
                                  ),

                                  // Tombol Tambah
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        bahan.jumlah++;
                                      });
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
                    },
                  ),
                ),
              ],
            );
          },
        ),
        bottomSheet: Container(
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
                  Text("Total Estimasi", style: TextStyle(color: Colors.grey)),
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
                onPressed: hitungTotalBayar() > 0
                    ? () {
                      // 1. Kumpulkan semua item yang jumlahnya > 0
                        List<BahanModel> keranjang = [];
                        
                        for (var cat in dataLaundry) {
                          for (var item in cat.daftarBahan) {
                            if (item.jumlah > 0) {
                              item.kategori = cat.namaKategori; // Set kategori
                              keranjang.add(item);
                            }
                          }
                        }

                        // 2. Pindah ke halaman Checkout sambil membawa keranjang
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CheckoutScreen(itemsTerpilih: keranjang),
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
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.blue,
                                    ),
                                    child: Text('OK'),
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                  ),
                                ],
                              );
                            });
                      },
                child: Text("Lanjut", style: TextStyle(color: Colors.white)),
              )
            ],
          ),
        ),
      ),
    );
  }
}
