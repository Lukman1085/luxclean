import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // IMPORT AUTH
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
  // --- VARIABLES FILTER TANGGAL ---
  DateTime? _startDate;
  DateTime? _endDate;

  // Fungsi Pilih Rentang Tanggal
  Future<void> _pickDateRange() async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: LSColorPrimary,
            colorScheme: ColorScheme.light(primary: LSColorPrimary),
            buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end.add(Duration(hours: 23, minutes: 59, seconds: 59));
      });
    }
  }

  // Fungsi Reset Filter
  void _resetFilter() {
    setState(() {
      _startDate = null;
      _endDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 1. AMBIL USER ID SEKARANG
    User? user = FirebaseAuth.instance.currentUser;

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

        body: Column(
          children: [
            // --- SECTION FILTER ---
            Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: boxDecorationRoundedWithShadow(
                  12, 
                  backgroundColor: white,
                  shadowColor: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: LSColorPrimary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.date_range_rounded, color: LSColorPrimary, size: 20),
                    ),
                    12.width,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Periode", style: secondaryTextStyle(size: 11)),
                        4.height,
                        Text(
                          (_startDate != null && _endDate != null)
                              ? "${DateFormat('dd MMM').format(_startDate!)} - ${DateFormat('dd MMM').format(_endDate!)}"
                              : "Semua Waktu",
                          style: boldTextStyle(size: 14),
                        ),
                      ],
                    ).expand(),
                    if (_startDate == null)
                      AppButton(
                        text: "Filter",
                        color: LSColorPrimary,
                        textColor: white,
                        height: 32,
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        textStyle: boldTextStyle(color: white, size: 12),
                        onTap: _pickDateRange,
                      )
                    else
                      Row(
                        children: [
                          InkWell(
                            onTap: _pickDateRange,
                            child: Container(
                              padding: EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!), 
                                shape: BoxShape.circle
                              ),
                              child: Icon(Icons.edit, size: 16, color: Colors.grey),
                            ),
                          ),
                          12.width,
                          InkWell(
                            onTap: _resetFilter,
                            child: Container(
                              padding: EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1), 
                                shape: BoxShape.circle
                              ),
                              child: Icon(Icons.close, size: 16, color: Colors.red),
                            ),
                          ),
                        ],
                      )
                  ],
                ),
              ),
            ),
            
            // --- LIST PESANAN ---
            Expanded(
              child: user == null 
                ? Center(child: Text("Silakan login")) 
                : StreamBuilder<QuerySnapshot>(
                  // 2. QUERY DENGAN FILTER USER ID
                  stream: FirebaseFirestore.instance
                      .collection('orders')
                      .where('user_id', isEqualTo: user.uid) // <--- INI KUNCINYA
                      .orderBy('tgl_pesanan', descending: true)
                      .snapshots(),
                  builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
                    if (snapshot.hasError) {
                      // Cek Index Error
                      if (snapshot.error.toString().contains("failed-precondition")) {
                        return Center(child: Text("Butuh Index Firestore (Cek Console)"));
                      }
                      return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    var allData = snapshot.data!.docs;

                    // FILTER TANGGAL (Tetap jalan di sisi aplikasi)
                    if (_startDate != null && _endDate != null) {
                      allData = allData.where((doc) {
                        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                        if (data['tgl_pesanan'] == null) return false;
                        
                        DateTime tglPesan = DateTime.parse(data['tgl_pesanan']);
                        return tglPesan.isAfter(_startDate!) && tglPesan.isBefore(_endDate!);
                      }).toList();
                    }

                    // FILTER STATUS TAB
                    var listProses = allData.where((doc) {
                      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                      return (data['status'] ?? '') != 'Selesai';
                    }).toList();

                    var listSelesai = allData.where((doc) {
                      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                      return (data['status'] ?? '') == 'Selesai';
                    }).toList();

                    return TabBarView(
                      children: [
                        _buildOrderList(listProses, "Tidak ada pesanan aktif"),
                        _buildOrderList(listSelesai, "Belum ada riwayat selesai"),
                      ],
                    );
                  },
                ),
            ),
          ],
        ),
      ),
    );
  }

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