import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/components/OrderStatusCard.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';
// Pastikan import OrderStatusCard.dart sudah benar

class HistoryFragment extends StatefulWidget {
  @override
  _HistoryFragmentState createState() => _HistoryFragmentState();
}

class _HistoryFragmentState extends State<HistoryFragment> {
  // Stream mengambil semua order
  final Stream<QuerySnapshot> _usersStream = FirebaseFirestore.instance
      .collection('orders')
      .orderBy('tgl_pesanan', descending: true)
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Jumlah Tab
      child: Scaffold(
        backgroundColor: context.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text("Riwayat Pesanan",
              style: boldTextStyle(size: 18, color: white)),
          centerTitle: true,
          backgroundColor: LSColorPrimary,
          elevation: 0,
          automaticallyImplyLeading: true,

          leading: IconButton(
            icon:
                Icon(Icons.arrow_back, color: white), // Pastikan warnanya putih
            onPressed: () {
              // 1. Cari parent (OnBoardingScreen) di pohon widget
              final mainScreenState =
                  context.findAncestorStateOfType<OnBoardingScreenState>();

              // 2. Perintahkan untuk pindah ke Tab 0 (Beranda)
              mainScreenState?.changeTab(0);
            },
          ),

          // --- TAB BAR CONFIG ---
          bottom: TabBar(
            dividerColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "Dalam Proses"),
              Tab(text: "Selesai"),
            ],
          ),
        ),

        // STREAM BUILDER MEMBUNGKUS TAB VIEW
        body: StreamBuilder<QuerySnapshot>(
          stream: _usersStream,
          builder:
              (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
            // 1. Handle Loading & Error
            if (snapshot.hasError)
              return Center(child: Text('Terjadi kesalahan'));
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            // 2. Ambil Semua Data
            var allData = snapshot.data!.docs;

            // 3. FILTER DATA MENJADI 2 BAGIAN
            // List 1: Semua yang statusnya BUKAN "Selesai"
            var listProses = allData.where((doc) {
              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
              return (data['status'] ?? '') != 'Selesai';
            }).toList();

            // List 2: Semua yang statusnya "Selesai"
            var listSelesai = allData.where((doc) {
              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
              return (data['status'] ?? '') == 'Selesai';
            }).toList();

            // 4. TAMPILKAN KE TAB VIEW
            return TabBarView(
              children: [
                // TAB 1: Proses
                _buildOrderList(listProses, "Belum ada pesanan aktif"),

                // TAB 2: Selesai
                _buildOrderList(listSelesai, "Belum ada riwayat selesai"),
              ],
            );
          },
        ),
      ),
    );
  }

  // --- WIDGET HELPER UNTUK LIST ---
  // Kita buat fungsi ini agar kodingan tidak duplikat
  Widget _buildOrderList(List<DocumentSnapshot> docs, String emptyMessage) {
    if (docs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 60, color: Colors.grey[300]),
            10.height,
            Text(emptyMessage, style: secondaryTextStyle()),
          ],
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.all(16),
      children: docs.map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        // Panggil Widget Kartu Spesial
        return OrderStatusCard(data: data, docId: document.id);
      }).toList(),
    );
  }
}
