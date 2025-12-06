import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Pastikan sudah install intl

class PaymentSandboxScreen extends StatefulWidget {
  final int totalTagihan;
  final String orderId;

  PaymentSandboxScreen({required this.totalTagihan, required this.orderId});

  @override
  _PaymentSandboxScreenState createState() => _PaymentSandboxScreenState();
}

class _PaymentSandboxScreenState extends State<PaymentSandboxScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _timeLeft = 300; // 5 Menit waktu bayar
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    startTimer();
  }

  void startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _timer?.cancel();
        // Logika jika waktu habis (bisa tambahkan dialog timeout)
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  // Format Waktu Mundur (04:59)
  String get timerString {
    Duration duration = Duration(seconds: _timeLeft);
    String minutes =
        duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    String seconds =
        duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  // Format Rupiah
  String formatRupiah(int number) {
    return NumberFormat.currency(
            locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
        .format(number);
  }

  // SIMULASI BAYAR SUKSES
  void _simulateSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Column(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            SizedBox(height: 10),
            Text("Pembayaran Berhasil!"),
          ],
        ),
        content: Text("Dana telah diterima oleh sistem Laundry."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // Tutup Dialog
              Navigator.of(context)
                  .pop(true); // Kembali ke Checkout dengan status TRUE (Sukses)
            },
            child: Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Payment Gateway"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Column(
        children: [
          // 1. Header Informasi & Timer
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Total Tagihan", style: TextStyle(color: Colors.grey)),
                    Text(formatRupiah(widget.totalTagihan),
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    Text("Order ID: ${widget.orderId}",
                        style: TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: Colors.red[100],
                      borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      Icon(Icons.timer, size: 16, color: Colors.red),
                      SizedBox(width: 5),
                      Text(timerString,
                          style: TextStyle(
                              color: Colors.red, fontWeight: FontWeight.bold)),
                    ],
                  ),
                )
              ],
            ),
          ),

          // 2. Tab Bar (Pilihan Metode)
          TabBar(
            controller: _tabController,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: "QRIS / GoPay", icon: Icon(Icons.qr_code)),
              Tab(text: "Virtual Account", icon: Icon(Icons.account_balance)),
            ],
          ),

          // 3. Isi Tab
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // TAB 1: TAMPILAN QRIS
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Scan QR Code di bawah ini",
                          style: TextStyle(fontSize: 16)),
                      SizedBox(height: 20),
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(10)),
                        // GANTI 'assets/images/qris.png' dengan gambar QR kamu
                        child: Icon(Icons.qr_code_2, size: 200),
                      ),
                      SizedBox(height: 20),
                      Text("Otomatis mendeteksi pembayaran...",
                          style: TextStyle(color: Colors.grey)),
                      SizedBox(height: 30),

                      // TOMBOL RAHASIA UNTUK DEMO
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                        onPressed: _simulateSuccess,
                        child: Text("Simulasi Bayar Sukses (Demo)"),
                      ),
                    ],
                  ),
                ),

                // TAB 2: TAMPILAN VIRTUAL ACCOUNT
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildVABox("BCA", "80777 0812 3456", Colors.blue),
                      SizedBox(height: 20),
                      _buildVABox("Mandiri", "88908 0812 3456", Colors.orange),
                      Spacer(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            minimumSize: Size(double.infinity, 50)),
                        onPressed: _simulateSuccess,
                        child: Text("Saya Sudah Transfer"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVABox(String bank, String vaNumber, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              child: Text(bank[0], style: TextStyle(color: color))),
          SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("$bank Virtual Account",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(vaNumber,
                  style: TextStyle(fontSize: 18, letterSpacing: 1.5)),
            ],
          ),
          Spacer(),
          TextButton(onPressed: () {}, child: Text("Salin"))
        ],
      ),
    );
  }
}
