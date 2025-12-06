import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/model/ListBahan.dart';
import 'package:laundry_service_app/utils/NumFormat.dart';
import 'PaymentSandboxScreen.dart';
import 'package:laundry_service_app/store/AppStore.dart';
import 'package:laundry_service_app/screens/LSOnBoardingScreen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<BahanModel> itemsTerpilih;

  CheckoutScreen({required this.itemsTerpilih});

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // Variabel State
  DateTime? _tglJemput;
  String? _selectedPaymentMethod;

  // PERBAIKAN 2: Inisialisasi langsung agar tidak kosong saat pertama buka
  String _alamatUser =
      "Perumahan baramuli dan harun regency blok b3 satu sama universitas hasanuddin";
  String _nomorTelpon = "+62 812 - 3456 - 7890";

  final List<String> _listMetodeBayar = [
    "QRIS / E-Wallet",
    "Transfer Bank (Virtual Account)",
    "Tunai (COD)"
  ];

  @override
  void initState() {
    super.initState();
    // Jika nanti ambil dari database (async), pastikan pakai setState
    _loadUserProfile();
  }

  void _loadUserProfile() {
    // Simulasi ambil data
    setState(() {
      // _alamatUser = userModel.alamat; // Contoh jika pakai model asli
    });
  }

  int get totalBayar {
    int total = 0;
    for (var item in widget.itemsTerpilih) {
      total += (item.harga * item.jumlah);
    }
    return total;
  }

  void _lanjutKePembayaran() async {
    // Validasi
    if (_alamatUser.isEmpty) {
      toast("Alamat kosong");
      return;
    }
    if (_nomorTelpon.isEmpty) {
      toast("Nomor Telpon kosong");
      return;
    }
    if (_tglJemput == null) {
      toast("Mohon pilih tanggal penjemputan!");
      return;
    }
    if (_selectedPaymentMethod == null) {
      toast("Mohon pilih metode pembayaran!");
      return;
    }

    try {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentSandboxScreen(
            totalTagihan: totalBayar,
            orderId: "ORD-${DateTime.now().millisecondsSinceEpoch}",
          ),
        ),
      );

      if (result == true) {
        // SUKSES
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: Text("Pesanan Diterima!"),
            content: Text("Kurir akan segera menjemput barang Anda."),
            // Di dalam Dialog Sukses
            actions: [
              TextButton(
                onPressed: () {
                  resetKeranjangBelanja();
                  Navigator.pop(ctx); // 1. Tutup Dialog dulu

                  // 2. Navigasi ke Halaman Utama (LSOnBoardingScreen)
                  // Kita pakai pushAndRemoveUntil agar user tidak bisa tekan Back ke halaman pembayaran lagi
                  Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (context) => LSOnBoardingScreen()),
                      (route) => false // Hapus semua riwayat halaman sebelumnya
                      );
                },
                child: Text("OK"),
              )
            ],
          ),
        );
      } else {
        // BATAL
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Pembayaran dibatalkan"),
              backgroundColor: Colors.orange),
        );
      }
    } catch (e) {
      // ERROR
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _pilihTanggal() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(Duration(days: 14)),
    );

    if (picked != null && picked != _tglJemput) {
      setState(() {
        _tglJemput = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Ringkasan Pesanan"),
        backgroundColor: context.cardColor,
        elevation: 1,
        iconTheme: IconThemeData(),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECTION 1: ALAMAT (FIXED OVERFLOW) ---
            Text("Alamat Penjemputan",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment
                    .center, // Agar Icon tetap di atas jika teks panjang
                children: [
                  Icon(Icons.location_on, color: Colors.blue, size: 28),
                  SizedBox(width: 10), // Beri jarak antara icon dan teks

                  // SOLUSI: Bungkus Column dengan Expanded
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 4),

                        // ISI ALAMAT
                        Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Text(
                            _alamatUser,
                            style: TextStyle(fontSize: 15),
                            textAlign: TextAlign
                                .left, // Justify kadang bikin spasi aneh di mobile
                            softWrap:
                                true, // Pastikan ini true (defaultnya true)
                            maxLines: 3, // Opsional: Batasi maks 3 baris
                            overflow: TextOverflow
                                .ellipsis, // Opsional: Kasih titik-titik (...) jika kepanjangan
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                      onPressed: () {},
                      icon: Icon(Icons.edit, color: Colors.grey)),
                ],
              ),
            ),

            SizedBox(height: 15),

            Text("Nomor Telpon",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 4),
            Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                padding:
                    EdgeInsets.only(left: 16, right: 16, top: 5, bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.phone, color: Colors.blue, size: 28),
                    SizedBox(width: 10),
                    Expanded(
                        child: Text(
                      "+62 812 - 3456 - 7890",
                      style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey[700],
                          letterSpacing: 1.8),
                    )),
                    IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.edit, color: Colors.grey)),
                  ],
                )),

            SizedBox(height: 15),

            // --- SECTION 2: JADWAL JEMPUT ---
            Text("Jadwal Penjemputan",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 8),
            InkWell(
              onTap: _pilihTanggal,
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: _tglJemput == null
                          ? Colors.red
                          : Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                  color: context.cardColor,
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.blue),
                    SizedBox(width: 12),
                    Text(
                      _tglJemput == null
                          ? "Pilih Tanggal (Wajib Diisi)"
                          : DateFormat('EEEE, d MMMM yyyy', 'id_ID')
                              .format(_tglJemput!),
                      style: TextStyle(
                          fontWeight: _tglJemput == null
                              ? FontWeight.normal
                              : FontWeight.bold),
                    ),
                    Spacer(),
                    Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),

            SizedBox(height: 15),

            // --- SECTION 3: METODE PEMBAYARAN ---
            Text("Metode Pembayaran",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: context.cardColor,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: _listMetodeBayar.map((metode) {
                  return RadioListTile<String>(
                    title: Text(metode, style: TextStyle(fontSize: 14)),
                    value: metode,
                    groupValue: _selectedPaymentMethod,
                    activeColor: Colors.blue,
                    dense: true,
                    onChanged: (value) {
                      setState(() {
                        _selectedPaymentMethod = value;
                      });
                    },
                  );
                }).toList(),
              ),
            ),

            SizedBox(height: 15),

            // --- SECTION 4: LIST ITEM ---
            Text("Detail Item",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),

            SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ListView.builder(
                padding: EdgeInsets.all(16),
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: widget.itemsTerpilih.length,
                itemBuilder: (ctx, i) {
                  final item = widget.itemsTerpilih[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("${item.kategori} ${item.nama}",
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            Text(
                                "${item.jumlah} x ${NumberFormat.decimalPattern('id').format(item.harga)}",
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                        Text(
                            "Rp ${NumberFormat.decimalPattern('id').format(item.harga * item.jumlah)}",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 15),

            Text("Ringkasan Pesanan",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              padding: EdgeInsets.all(16),
              child: Column(
                spacing: 18,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Total Harga Layanan",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                          "Rp ${NumberFormat.decimalPattern('id').format(totalBayar)}",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Biaya Antar & Jemput",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text("Rp 0",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Diskon",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text("Rp 0",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Divider(
                    height: 1,
                    thickness: 0.5,
                    color: context.iconColor,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Total",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                          "Rp ${NumberFormat.decimalPattern('id').format(totalBayar)}",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _lanjutKePembayaran,
                child: Text("Bayar Sekarang",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ),
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
