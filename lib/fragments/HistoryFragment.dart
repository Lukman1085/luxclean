import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/components/OrderStatusCard.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';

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
      length: 2,
      child: Scaffold(
        backgroundColor: context.scaffoldBackgroundColor, 
        appBar: AppBar(
          title: Text("Riwayat Pesanan",
              style: boldTextStyle(size: 18, color: LSColorPrimary)), 
          centerTitle: true,
          
          backgroundColor: Colors.transparent, 
          elevation: 0,
          automaticallyImplyLeading: false,

          leadingWidth: 80, 

         
          leading: Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 8.0), 
            child: Container(
              decoration: BoxDecoration(
                color: LSColorPrimary,
                shape: BoxShape.circle,
                boxShadow: defaultBoxShadow(blurRadius: 5),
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

          bottom: TabBar(
            dividerColor: Colors.grey.withOpacity(0.2),
            labelColor: LSColorPrimary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: LSColorPrimary,
            indicatorSize: TabBarIndicatorSize.label,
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
            var listProses = allData.where((doc) {
              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
              return (data['status'] ?? '') != 'Selesai';
            }).toList();

            var listSelesai = allData.where((doc) {
              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
              return (data['status'] ?? '') == 'Selesai';
            }).toList();

            // 4. TAMPILKAN KE TAB VIEW
            return TabBarView(
              children: [
                _buildOrderList(listProses, "Belum ada pesanan aktif"),
                _buildOrderList(listSelesai, "Belum ada riwayat selesai"),
              ],
            );
          },
        ),
      ),
    );
  }

  // --- WIDGET HELPER UNTUK LIST ---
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
        return OrderStatusCard(data: data, docId: document.id);
      }).toList(),
    );
  }
}