import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/utils/LSColors.dart'; // Pastikan import ini ada

class SavedAddressesScreen extends StatefulWidget {
  @override
  _SavedAddressesScreenState createState() => _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  // Data Dummy untuk simulasi tampilan (Nanti bisa diganti dengan StreamBuilder Firebase)
  List<Map<String, dynamic>> addressList = [
    {
      "label": "Rumah",
      "address": "Jalan Poros Malino, Kel. Romang Lompoa, Kec. Bontomarannu, Kab. Gowa, Sulawesi Selatan, 92171",
      "isPrimary": true,
    },
    {
      "label": "Kantor",
      "address": "Jl. A. P. Pettarani No.102, Bua Kana, Kec. Rappocini, Kota Makassar, Sulawesi Selatan 90222",
      "isPrimary": false,
    }
  ];

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    // Set status bar agar ikon tetap terlihat
    setStatusBarColor(context.scaffoldBackgroundColor, statusBarIconBrightness: Brightness.dark);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor, // Atau Colors.grey[50]
      body: SafeArea(
        child: Column(
          children: [
            // --- CUSTOM HEADER (Sesuai Gambar) ---
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  // Tombol Back Bulat
                  Container(
                    decoration: BoxDecoration(color: LSColorPrimary, shape: BoxShape.circle),
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: white),
                      onPressed: () {
                        finish(context);
                      },
                    ),
                  ),
                  16.width,
                  // Judul Halaman
                  Text("Alamat Tersimpan", style: boldTextStyle(size: 20)).expand(),
                  
                  // Tombol Tambah Kecil
                  AppButton(
                    text: "Tambah",
                    color: LSColorPrimary,
                    textColor: white,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    height: 35, // Tinggi tombol diperkecil
                    shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    textStyle: boldTextStyle(color: white, size: 12),
                    onTap: () {
                      // Navigasi ke halaman Form Tambah Alamat
                      toast("Buka Form Tambah Alamat");
                    },
                  )
                ],
              ),
            ),

            // --- LIST ALAMAT ---
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: addressList.length,
                itemBuilder: (context, index) {
                  var data = addressList[index];
                  
                  return Container(
                    margin: EdgeInsets.only(bottom: 20),
                    decoration: boxDecorationRoundedWithShadow(
                      16, // Radius sudut card
                      backgroundColor: white,
                      shadowColor: Colors.grey.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // BAGIAN ATAS (HEADER CARD - BIRU)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: LSColorPrimary,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(data['label'], style: boldTextStyle(color: white, size: 16)),
                              Icon(Icons.more_horiz, color: white).onTap(() {
                                // Tampilkan BottomSheet untuk Edit/Hapus
                                toast("Edit atau Hapus ${data['label']}");
                              }),
                            ],
                          ),
                        ),
                        
                        // BAGIAN BAWAH (BODY CARD - PUTIH)
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: white,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                            ),
                          ),
                          child: Text(
                            data['address'],
                            style: primaryTextStyle(size: 14, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      
      // Floating Action Button di tengah bawah (Sesuai potongan gambar navbar)
      floatingActionButton: FloatingActionButton(
        backgroundColor: white,
        child: Icon(Icons.add, color: LSColorPrimary, size: 30),
        onPressed: () {
            // Aksi tambahan jika diperlukan
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: LSColorPrimary,
        child: Container(height: 60), // Dummy navbar container
      ),
    );
  }
}