import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/components/OrderStatusCard.dart';
// Sesuaikan import warna kamu

class HistoryFragment extends StatefulWidget {
  @override
  _HistoryFragmentState createState() => _HistoryFragmentState();
}

class _HistoryFragmentState extends State<HistoryFragment> {
  // Ambil data order dari Firebase secara Realtime
  final Stream<QuerySnapshot> _usersStream = FirebaseFirestore.instance
      .collection('orders')
      .orderBy('tgl_pesanan', descending: true) // Yang terbaru di atas
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: appBarWidget(
        "Riwayat",               
        color: LSColorPrimary,    
        textColor: white,         
        showBack: true,         
        elevation: 0,             
        center: true,            
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _usersStream,
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          // 1. Loading
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          // 2. Data Kosong
          if (snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey),
                  Text("Belum ada riwayat pesanan", style: secondaryTextStyle()),
                ],
              ),
            );
          }

          // 3. Data Ada -> Tampilkan List
          return ListView(
            padding: EdgeInsets.all(16),
            children: snapshot.data!.docs.map((DocumentSnapshot document) {
              Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
              // Panggil Widget Kartu Spesial kita
              return OrderStatusCard(data: data, docId: document.id);
            }).toList(),
          );
        },
      ),
    );
  }
}

