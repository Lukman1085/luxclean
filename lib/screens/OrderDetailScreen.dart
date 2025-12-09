import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId; // Kita butuh ID Order untuk ambil datanya

  OrderDetailScreen({required this.orderId});

  @override
  _OrderDetailScreenState createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  Timer? _timer;

  // DAFTAR STATUS (Sama seperti di History)
  final List<String> statusFlow = [
    "Menunggu Konfirmasi",
    "Dijemput Kurir",
    "Sedang Dicuci",
    "Sedang Diantar",
    "Sampai Tujuan",
    "Selesai"
  ];

  final List<IconData> statusIcons = [
    Icons.assignment_late,
    Icons.directions_bike,
    Icons.local_laundry_service,
    Icons.local_shipping,
    Icons.home,
    Icons.check_circle
  ];

  @override
  void initState() {
    super.initState();
    // Kita jalankan juga Robot Admin di sini agar saat user memantau detail,
    // statusnya tetap berjalan otomatis.
    _startAutoUpdate();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // LOGIKA ROBOT ADMIN (Sama seperti History, agar update tetap jalan)
  void _startAutoUpdate() {
    _timer = Timer.periodic(Duration(seconds: 10), (timer) async {
      if (!mounted) return;

      // Ambil data terbaru dulu untuk cek status sekarang
      var doc = await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).get();
      if (!doc.exists) return;

      String currentStatus = doc['status'] ?? "Menunggu Konfirmasi";
      int currentIndex = statusFlow.indexOf(currentStatus);

      // Jika belum selesai, update ke tahap berikutnya
      if (currentIndex < statusFlow.length - 1 && currentIndex != -1) {
        String nextStatus = statusFlow[currentIndex + 1];
        print("🤖 Detail Screen: Update ke $nextStatus");
        
        FirebaseFirestore.instance
            .collection('orders')
            .doc(widget.orderId)
            .update({'status': nextStatus});
            
        if (currentIndex + 1 == statusFlow.length - 1) {
          timer.cancel();
        }
      } else {
        timer.cancel(); // Stop jika sudah selesai
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detail Pesanan"),
        centerTitle: true,
        backgroundColor: context.cardColor,
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        // Mendengarkan SATU dokumen spesifik berdasarkan ID
        stream: FirebaseFirestore.instance.collection('orders').doc(widget.orderId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || !snapshot.data!.exists) return Center(child: Text("Pesanan tidak ditemukan"));

          // Parsing Data
          Map<String, dynamic> data = snapshot.data!.data() as Map<String, dynamic>;
          
          String currentStatus = data['status'] ?? "Menunggu Konfirmasi";
          int currentStep = statusFlow.indexOf(currentStatus);
          if (currentStep == -1) currentStep = 0;

          // Format Data
          var tglPesanan = data['tgl_pesanan'] != null 
              ? DateFormat('dd MMMM yyyy, HH:mm').format(DateTime.parse(data['tgl_pesanan'])) 
              : "-";
          var tglJemput = data['tgl_jemput'] != null 
              ? DateFormat('dd MMMM yyyy').format(DateTime.parse(data['tgl_jemput'])) 
              : "-";
              
          List items = data['items'] ?? [];
          int totalHarga = data['total_harga'] ?? 0;

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. HEADER ID ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Order ID", style: secondaryTextStyle()),
                    Text(widget.orderId.toUpperCase(), style: boldTextStyle(size: 14)),
                  ],
                ),
                8.height,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Tanggal Pesan", style: secondaryTextStyle()),
                    Text(tglPesanan, style: primaryTextStyle(size: 14)),
                  ],
                ),
                
                Divider(height: 30),

                // --- 2. STATUS TRACKER (Horizontal) ---
                Text("Status Pesanan", style: boldTextStyle(size: 16)),
                20.height,
                SizedBox(
                  height: 60,
                  child: Row(
                    children: List.generate(statusFlow.length, (index) {
                      bool isCompleted = index < currentStep;
                      bool isActive = index == currentStep;
                      bool isLast = index == statusFlow.length - 1;

                      return Expanded(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: Container(height: 2, color: index == 0 ? Colors.transparent : (index <= currentStep ? Colors.green : Colors.grey[300]))),
                                Container(
                                  width: 30, height: 30,
                                  decoration: BoxDecoration(
                                    color: isCompleted ? Colors.green : (isActive ? Colors.blue : Colors.grey[200]),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(statusIcons[index], size: 16, color: isCompleted || isActive ? Colors.white : Colors.grey),
                                ),
                                Expanded(child: Container(height: 2, color: isLast ? Colors.transparent : (index < currentStep ? Colors.green : Colors.grey[300]))),
                              ],
                            ),
                            4.height,
                            // Teks status kecil di bawah icon (hanya muncul jika aktif/selesai agar tidak penuh)
                            if (isActive || isCompleted)
                              Text(statusFlow[index], 
                                style: secondaryTextStyle(size: 8, color: isActive ? Colors.blue : Colors.green), 
                                textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis)
                          ],
                        ),
                      );
                    }),
                  ),
                ),
                


                20.height,

                // --- 3. INFORMASI PENGIRIMAN ---
                Text("Informasi Pengiriman", style: boldTextStyle(size: 16)),
                10.height,
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: boxDecorationRoundedWithShadow(8, backgroundColor: context.cardColor),
                  child: Column(
                    children: [
                      _buildInfoRow(Icons.person, "Penerima", data['nama_penerima'] ?? 'User'),
                      Divider(),
                      _buildInfoRow(Icons.phone, "Nomor HP", data['no_hp'] ?? '-'),
                      Divider(),
                      _buildInfoRow(Icons.location_on, "Alamat Jemput", data['alamat'] ?? '-'),
                      Divider(),
                      _buildInfoRow(Icons.calendar_today, "Jadwal Jemput", tglJemput),
                    ],
                  ),
                ),

                20.height,

                // --- 4. DETAIL ITEM ---
                Text("Rincian Item", style: boldTextStyle(size: 16)),
                10.height,
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: boxDecorationRoundedWithShadow(8, backgroundColor: context.cardColor),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => Divider(),
                    itemBuilder: (context, index) {
                      var item = items[index];
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['nama'], style: boldTextStyle(size: 14)),
                              Text("${item['kategori']}", style: secondaryTextStyle(size: 12)),
                            ],
                          ),
                          Row(
                            children: [
                              Text("${item['jumlah']} x ", style: secondaryTextStyle()),
                              Text(
                                "Rp ${NumberFormat.decimalPattern('id').format(item['harga'])}",
                                style: primaryTextStyle(),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),

                20.height,

                // --- 5. RINGKASAN PEMBAYARAN ---
                Text("Ringkasan Pembayaran", style: boldTextStyle(size: 16)),
                10.height,
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: boxDecorationRoundedWithShadow(8, backgroundColor: context.cardColor),
                  child: Column(
                    children: [
                      _buildPaymentRow("Metode Bayar", data['metode_bayar'] ?? '-'),
                      _buildPaymentRow("Subtotal", "Rp ${NumberFormat.decimalPattern('id').format(totalHarga)}"),
                      _buildPaymentRow("Biaya Antar", "Gratis"),
                      Divider(thickness: 1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Total Bayar", style: boldTextStyle(size: 16)),
                          Text("Rp ${NumberFormat.decimalPattern('id').format(totalHarga)}", 
                              style: boldTextStyle(size: 18, color: Colors.green)),
                        ],
                      ),
                    ],
                  ),
                ),
                
                30.height,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        10.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: secondaryTextStyle(size: 12)),
              Text(value, style: primaryTextStyle(size: 14)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildPaymentRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: secondaryTextStyle()),
          Text(value, style: boldTextStyle(size: 14)),
        ],
      ),
    );
  }
}