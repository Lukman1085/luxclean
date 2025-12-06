import 'package:flutter/material.dart';
import 'package:laundry_service_app/components/PurchaseMoreScreen.dart';
import 'package:nb_utils/nb_utils.dart';

import '../components/LSBookingComponents.dart';
import '../main.dart';
import '../utils/LSColors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:laundry_service_app/model/ListBahan.dart'; // Pastikan import ini benar

void uploadDataKeFirebase() async {
  print("🚀 Mulai Upload Data...");

  // Kita gunakan koleksi bernama 'menu_laundry'
  CollectionReference menuRef = FirebaseFirestore.instance.collection('menu_laundry');

  // Loop semua kategori (Jaket, Gaun, dll)
  for (var kategori in dataLaundry) {
    try {
      // Teknik agar tidak duplikat: Gunakan Nama Kategori sebagai ID Dokumen
      // Jadi dokumennya bernama "Jaket", "Gaun", bukan kode acak
      await menuRef.doc(kategori.namaKategori).set(kategori.toMap());
      
      print("✅ Berhasil upload: ${kategori.namaKategori}");
    } catch (e) {
      print("❌ Gagal upload ${kategori.namaKategori}: $e");
    }
  }
  print("🎉 SEMUA DATA SELESAI DI-UPLOAD!");
}

class HistoryFragment extends StatefulWidget {
  static String tag = '/HistoryFragment';

  @override
  HistoryFragmentState createState() => HistoryFragmentState();
}

class HistoryFragmentState extends State<HistoryFragment> {
  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    await 2.microseconds.delay;
    setStatusBarColor(context.cardColor);
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        // Di dalam Scaffold
floatingActionButton: FloatingActionButton(
  backgroundColor: Colors.red, // Warna merah biar kelihatan kalau ini tombol bahaya
  child: Icon(Icons.cloud_upload),
  onPressed: () {
    // Panggil fungsi tadi
    uploadDataKeFirebase();
    
    // Tampilkan notif biar tau kalau sudah dipencet
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Sedang mengupload data... Cek Terminal!")),
    );
  },
),
        backgroundColor: context.scaffoldBackgroundColor,
        appBar: appBarWidget(
          'History',
          center: true,
          showBack: false,
          color: context.cardColor,
          bottom: TabBar(
            labelStyle: boldTextStyle(color: black, size: 18),
            unselectedLabelStyle: secondaryTextStyle(size: 16),
            labelColor: LSColorPrimary,
            unselectedLabelColor: appStore.isDarkModeOn ? white : black,
            isScrollable: false,
            tabs: [
              Tab(
                child: Align(
                  alignment: Alignment.center,
                  child: Text('In Progress'),
                ),
              ),
              Tab(
                child: Align(
                  alignment: Alignment.center,
                  child: Text('Completed'),
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            LSBookingComponents(),
            PurchaseMoreScreen(),
          ],
        ),
      ),
    );
  }
}
