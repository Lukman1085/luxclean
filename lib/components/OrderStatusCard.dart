import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/screens/OrderDetailScreen.dart';

class OrderStatusCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final String docId;

  OrderStatusCard({required this.data, required this.docId});

  @override
  _OrderStatusCardState createState() => _OrderStatusCardState();
}

class _OrderStatusCardState extends State<OrderStatusCard> {
  Timer? _timer;

  // 1. DAFTAR NAMA STATUS
  final List<String> statusFlow = [
    "Menunggu Konfirmasi", // 0
    "Dijemput Kurir",      // 1
    "Sedang Dicuci",       // 2
    "Sedang Diantar",      // 3
    "Sampai Tujuan",       // 4
    "Selesai"              // 5
  ];

  // 2. DAFTAR ICON YANG COCOK (Harus urut sesuai statusFlow)
  final List<IconData> statusIcons = [
    Icons.assignment_late,       // Menunggu
    Icons.directions_bike,       // Jemput
    Icons.local_laundry_service, // Cuci (Mesin Cuci)
    Icons.local_shipping,        // Antar (Truk/Mobil)
    Icons.home,                  // Sampai
    Icons.check_circle           // Selesai
  ];

  @override
  void initState() {
    super.initState();
    _startAutoUpdate();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // --- LOGIKA ROBOT ADMIN (TETAP SAMA) ---
  void _startAutoUpdate() {
    String currentStatus = widget.data['status'] ?? "Menunggu Konfirmasi";
    int currentIndex = statusFlow.indexOf(currentStatus);

    if (currentIndex < statusFlow.length - 1 && currentIndex != -1) {
      _timer = Timer.periodic(Duration(seconds: 5), (timer) {
        if (!mounted) return;

        int nextIndex = currentIndex + 1;
        if (nextIndex < statusFlow.length) {
          String nextStatus = statusFlow[nextIndex];
          
          FirebaseFirestore.instance
              .collection('orders')
              .doc(widget.docId)
              .update({'status': nextStatus});
              
          currentIndex = nextIndex;
          if (nextIndex == statusFlow.length - 1) {
            timer.cancel();
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Parsing Data
    String currentStatus = widget.data['status'] ?? "Menunggu Konfirmasi";
    int currentStep = statusFlow.indexOf(currentStatus);
    // Jika status tidak dikenal, anggap step 0
    if (currentStep == -1) currentStep = 0;

    int totalHarga = widget.data['total_harga'] ?? 0;
    String tgl = widget.data['tgl_pesanan'] != null 
        ? DateFormat('dd MMM, HH:mm').format(DateTime.parse(widget.data['tgl_pesanan'])) 
        : "-";
    List items = widget.data['items'] ?? [];

<<<<<<< HEAD
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 3,
      shadowColor: Colors.grey.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER: ID & TANGGAL ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8)
                  ),
                  child: Text("ID: ...${widget.docId.substring(widget.docId.length - 5)}", 
                    style: boldTextStyle(size: 12, color: Color.fromARGB(255, 9, 31, 91))),
                ),
                Text(tgl, style: secondaryTextStyle(size: 12)),
              ],
            ),
            
            20.height, // Spacer
            // --- TEKS STATUS SAAT INI (BESAR) ---
            Row(
              children: [
                Text("Status Pesanan:", style: secondaryTextStyle(size: 16)),
                Spacer(),
                Text(
                  currentStatus, // "Sedang Dicuci", dll
                  style: boldTextStyle(size: 18, color: Color.fromARGB(255, 9, 31, 91)),
                ),
              ],
            ),

            10.height,

            // --- HORIZONTAL STEPPER UI ---
            SizedBox(
              height: 40, // Tinggi area icon
              child: Row(
                children: List.generate(statusFlow.length, (index) {
                  // Cek Logic State
                  bool isCompleted = index < currentStep;
                  bool isActive = index == currentStep;
                  bool isLast = index == statusFlow.length - 1;

                  return Expanded(
                    child: Row(
                     
                      children: [
                        // 1. BULATAN ICON
                        Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            // Warna Warni sesuai state
                            color: isCompleted ? Colors.green 
                                 : (isActive ? Colors.blue : Colors.grey[200]),
                            shape: BoxShape.circle,
                            boxShadow: isActive ? [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 8, spreadRadius: 2)] : null
                          ),
                          child: Icon(
                            statusIcons[index], // Icon sesuai list di atas
                            size: 16,
                            color: isCompleted || isActive ? Colors.white : Colors.grey,
                          ),
                        ),
                    
                        // 2. GARIS PENGHUBUNG (Kecuali item terakhir)
                        if (!isLast)
                          Expanded(
                            child: Container(
                              height: 3,
                              color: index < currentStep ? Colors.green : Colors.grey[200],
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ),
            ),

            12.height,

            

            Divider(height: 30),

            // --- LIST BARANG RINGKAS ---
            ...items.take(2).map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
=======
    return GestureDetector(
      onTap: () {
        // Navigasi ke Detail Screen sambil bawa ID Document
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailScreen(orderId: widget.docId),
          ),
        );
      },
      child: Card(
        margin: EdgeInsets.only(bottom: 16),
        elevation: 3,
        shadowColor: Colors.grey.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER: ID & TANGGAL ---
              Row(
>>>>>>> a5df9dab06f61f1f879665a94c523e9a523070c2
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8)
                    ),
                    child: Text("ID: ...${widget.docId.substring(widget.docId.length - 5)}", 
                      style: boldTextStyle(size: 12, color: Colors.blue)),
                  ),
                  Text(tgl, style: secondaryTextStyle(size: 12)),
                ],
              ),
              
              20.height, // Spacer
              // --- TEKS STATUS SAAT INI (BESAR) ---
              Row(
                children: [
                  Text("Status Pesanan:", style: secondaryTextStyle(size: 16)),
                  Spacer(),
                  Text(
                    currentStatus, // "Sedang Dicuci", dll
                    style: boldTextStyle(size: 18, color: Colors.blueAccent),
                  ),
                ],
              ),
      
              10.height,
      
              // --- HORIZONTAL STEPPER UI ---
              SizedBox(
                height: 40, // Tinggi area icon
                child: Row(
                  children: List.generate(statusFlow.length, (index) {
                    // Cek Logic State
                    bool isCompleted = index < currentStep;
                    bool isActive = index == currentStep;
                    bool isLast = index == statusFlow.length - 1;
      
                    return Expanded(
                      child: Row(
                       
                        children: [
                          // 1. BULATAN ICON
                          Container(
                            width: 32, height: 32,
                            decoration: BoxDecoration(
                              // Warna Warni sesuai state
                              color: isCompleted ? Colors.green 
                                   : (isActive ? Colors.blue : Colors.grey[200]),
                              shape: BoxShape.circle,
                              boxShadow: isActive ? [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 8, spreadRadius: 2)] : null
                            ),
                            child: Icon(
                              statusIcons[index], // Icon sesuai list di atas
                              size: 16,
                              color: isCompleted || isActive ? Colors.white : Colors.grey,
                            ),
                          ),
                      
                          // 2. GARIS PENGHUBUNG (Kecuali item terakhir)
                          if (!isLast)
                            Expanded(
                              child: Container(
                                height: 3,
                                color: index < currentStep ? Colors.green : Colors.grey[200],
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
      
              12.height,
      
              
      
              Divider(height: 30),
      
              // --- LIST BARANG RINGKAS ---
              ...items.take(2).map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${item['jumlah']}x ${item['nama']}", style: primaryTextStyle(size: 14)),
                  ],
                ),
              )).toList(),
              
              if (items.length > 2)
                Text("+ ${items.length - 2} item lainnya...", style: secondaryTextStyle(size: 11)),
      
              10.height,
      
              // --- TOTAL HARGA ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Total Tagihan", style: boldTextStyle(size: 14)),
                  Text(
                    "Rp ${NumberFormat.decimalPattern('id').format(totalHarga)}",
                    style: boldTextStyle(color: Colors.green, size: 16),
                  ),
                ],
              ),
      
              // Info Demo
              if (currentStatus != "Selesai")
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Center(child: Text("Auto-update tiap 10 detik (Demo)", style: secondaryTextStyle(size: 10, color: Colors.orange))),
                )
            ],
          ),
        ),
      ),
    );
  }
}