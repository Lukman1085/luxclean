import 'package:flutter/material.dart';
import 'package:laundry_service_app/model/ListBahan.dart';
import 'package:laundry_service_app/utils/NumFormat.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'PaymentSandboxScreen.dart';

// Halaman ini menerima data dari halaman sebelumnya
class CheckoutScreen extends StatefulWidget {
  final List<BahanModel> itemsTerpilih; // Data lemparan dari halaman pilih menu

  CheckoutScreen({required this.itemsTerpilih});

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  DateTime? _tglJemput;
  TextEditingController _alamatController = TextEditingController();

  int get totalBayar {
    int total = 0;
    for (var item in widget.itemsTerpilih) {
      total += (item.harga * item.jumlah);
    }
    return total;
  }

  void _lanjutKePembayaran() async {
  // 1. Navigasi ke Halaman Payment Sandbox
  // Kita pakai 'await' untuk menunggu hasil dari halaman tersebut
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => PaymentSandboxScreen(
        totalTagihan: totalBayar, // Ambil dari variable totalHarga kamu
        orderId: "ORD-2023-001", // Ambil dari ID Transaksi kamu
      ),
    ),
  );

  // 2. Cek Hasil Balikan
  if (result == true) {
    // JIKA BAYAR SUKSES
    print("Pembayaran Berhasil! Simpan ke Firebase...");
    
    // Disini kamu bisa panggil fungsi:
    // await FirebaseService.simpanOrder(orderModel);

    // Lalu pindah ke halaman Sukses/Home
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Transaksi Berhasil!"), backgroundColor: Colors.green),
    );
    
    // Navigator.popUntil(context, (route) => route.isFirst); // Balik ke Home
  } else {
    // JIKA DIBATALKAN / BACK
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Pembayaran Dibatalkan"), backgroundColor: Colors.red),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: AppBar(title: Text("Ringkasan Pesanan")),
      body: Padding(
        padding: const EdgeInsets.only(left: 16.0, right: 16.0),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: context.cardColor,
                  boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, offset: Offset(0, 2))],
                ),
                padding: EdgeInsets.all(8),
                //color: context.cardColor,
                child: TextField(
                  controller: _alamatController,
                  decoration: InputDecoration(
                    labelText: "Alamat Lengkap",
          
                  ),
                  maxLines: 3,
                ),
              ),
              // BAGIAN 1: DAFTAR BARANG
              Text("Barang yang akan dicuci:", style: TextStyle(fontWeight: FontWeight.bold)),
              ListView.builder(
                shrinkWrap: true, // Agar tidak error di dalam ScrollView
                physics: NeverScrollableScrollPhysics(),
                itemCount: widget.itemsTerpilih.length,
                itemBuilder: (ctx, i) {
                  final item = widget.itemsTerpilih[i];
                  return ListTile(
                    title: Text(
                          "${item.kategori} ${item.nama}", 
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                    subtitle: Text("${item.jumlah} x Rp ${NumberFormat.decimalPattern('id').format(item.harga)}"),
                    trailing: Text("Rp ${NumberFormat.decimalPattern('id').format(item.harga * item.jumlah)}"),
                  );
                },
              ),
        
              // BAGIAN 2: INFO PENJEMPUTAN (PENTING!)
              Text("Jadwal Penjemputan", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
        
              SizedBox(height: 10),
              ListTile(
                tileColor: Colors.grey[200],
                leading: Icon(Icons.calendar_today),
                title: Text(_tglJemput == null 
                    ? "Pilih Tanggal Jemput" 
                    : "${_tglJemput!.day}/${_tglJemput!.month}/${_tglJemput!.year}"),
                onTap: () async {
                  // Munculkan Kalender
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(Duration(days: 7)),
                  );
                  if (picked != null) setState(() => _tglJemput = picked);
                },
              ),
        
              SizedBox(height: 30),
              
              // BAGIAN 3: TOTAL & TOMBOL BAYAR
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Total Bayar", style: TextStyle(fontSize: 18)),
                  Text(NumberFormat.decimalPattern('id').format(totalBayar), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
                ],
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(padding: EdgeInsets.all(15)),
                  onPressed: () {
                    // DISINI LOGIKA MENYIMPAN ORDER KE DATABASE / DUMMY
                    _lanjutKePembayaran();
                  },
                  child: Text("Pilih Pembayaran"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}