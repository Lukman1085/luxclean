import 'package:flutter/material.dart';
import 'package:laundry_service_app/components/PurchaseMoreScreen.dart';
import 'package:nb_utils/nb_utils.dart';

import '../components/LSBookingComponents.dart';
import '../main.dart';
import '../utils/LSColors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:laundry_service_app/model/ListBahan.dart'; // Pastikan import ini ada

// Fungsi Gabungan: Hapus dulu, baru Upload
void resetDanUploadData() async {
  print("🧹 [1] Mulai membersihkan data lama...");
  CollectionReference menuRef =
      FirebaseFirestore.instance.collection('menu_laundry');

  try {
    // LANGKAH 1: HAPUS SEMUA DATA LAMA
    // Ambil snapshot (daftar) semua dokumen yang ada sekarang
    var snapshots = await menuRef.get();

    // Loop dan hapus satu per satu
    for (var doc in snapshots.docs) {
      await doc.reference.delete();
      print("🗑️ Menghapus: ${doc.id}");
    }
    print("✨ Data lama sudah bersih!");

    // LANGKAH 2: UPLOAD DATA BARU
    // (Copy logika dari fungsi uploadDataKeFirebase sebelumnya ke sini)
    print("🚀 [2] Mulai upload data baru...");

    for (var kategori in dataLaundry) {
      // Gunakan nama kategori sebagai ID Dokumen
      await menuRef.doc(kategori.namaKategori).set(kategori.toMap());
      print("✅ Berhasil upload: ${kategori.namaKategori}");
    }

    print("🎉 SUKSES! Database sudah diperbarui dengan data kodingan terbaru.");
  } catch (e) {
    print("❌ Terjadi kesalahan: $e");
  }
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
          backgroundColor:
              Colors.red, // Warna merah biar kelihatan kalau ini tombol bahaya
          child: Icon(Icons.cloud_upload),
          onPressed: () {
            // Panggil fungsi tadi
            resetDanUploadData();

            // Tampilkan notif biar tau kalau sudah dipencet
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text("Sedang mengupload data... Cek Terminal!")),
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
