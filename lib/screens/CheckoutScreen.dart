import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/model/ListBahan.dart';
import 'package:laundry_service_app/utils/NumFormat.dart';
import 'PaymentSandboxScreen.dart';
import 'package:laundry_service_app/store/AppStore.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart'; // Ganti dengan path OnBoarding kamu
import 'package:laundry_service_app/main.dart'; // Pastikan orderStore ada di sini
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // WAJIB ADA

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

  // Variabel Lokal (Default sementara loading)
  String _alamatUser = "Sedang memuat alamat...";
  String _nomorTelpon = "Sedang memuat nomor...";
  String _namaUser = "User"; // Tambahan untuk data order

  final List<String> _listMetodeBayar = [
    "QRIS / E-Wallet",
    "Transfer Bank (Virtual Account)",
    "Tunai (COD)"
  ];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  // 1. AMBIL DATA DARI PROFIL (HANYA SEKALI SAAT BUKA)
  void _loadUserProfile() async {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();

        if (userDoc.exists) {
          Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
          setState(() {
            // Masukkan data Database ke Variabel Lokal
            _alamatUser = data['alamat'];

            _nomorTelpon = data['no_hp'];

            _namaUser = data['nama'] ?? "User Tamu";
          });
        }
      } catch (e) {
        toast("Gagal memuat profil: $e");
      }
    }
  }

  // 2. FUNGSI EDIT LOKAL (TIDAK UBAH PROFIL ASLI)
  void _showEditDialog(String title, bool isAddress) {
    // Isi text field dengan data yang ada sekarang
    TextEditingController tempController =
        TextEditingController(text: isAddress ? _alamatUser : _nomorTelpon);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Ubah $title"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Perubahan ini hanya berlaku untuk pesanan ini saja.",
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              SizedBox(height: 10),
              TextField(
                controller: tempController,
                maxLines: isAddress ? 3 : 1,
                keyboardType:
                    isAddress ? TextInputType.multiline : TextInputType.phone,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Masukkan $title baru",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                // HANYA UPDATE VARIABEL LOKAL (setState)
                setState(() {
                  if (isAddress) {
                    _alamatUser = tempController.text;
                  } else {
                    _nomorTelpon = tempController.text;
                  }
                });
                Navigator.pop(context);
              },
              child: Text("Gunakan"),
            )
          ],
        );
      },
    );
  }

  int get totalBayar {
    int total = 0;
    for (var item in widget.itemsTerpilih) {
      total += (item.harga * item.jumlah);
    }
    return total;
  }

  void _lanjutKePembayaran() async {
    // Validasi Input
    if (_alamatUser.isEmpty || _alamatUser.contains("belum diatur")) {
      toast("Mohon lengkapi alamat pengiriman");
      return;
    }
    if (_nomorTelpon.isEmpty || _nomorTelpon.contains("belum diatur")) {
      toast("Mohon lengkapi nomor telepon");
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
      // Masuk ke Halaman Bayar (Sandbox)
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentSandboxScreen(
            totalTagihan: totalBayar,
            orderId: "ORD-${DateTime.now().millisecondsSinceEpoch}",
          ),
        ),
      );

      // Cek Hasil Pembayaran
      if (result == true) {
        // --- PEMBAYARAN SUKSES ---
        User? user = FirebaseAuth.instance.currentUser;

        // A. SIAPKAN DATA UNTUK FIREBASE
        List<Map<String, dynamic>> itemsJson = widget.itemsTerpilih.map((item) {
          return {
            'nama': item.nama,
            'harga': item.harga,
            'jumlah': item.jumlah,
            'kategori': item.kategori,
            'imagePath': item.imagePath,
          };
        }).toList();

        // B. SIMPAN KE FIREBASE (COLLECTION 'orders')
        showDialog(
            context: context,
            barrierDismissible: false,
            builder: (c) => Center(child: CircularProgressIndicator()));

        await FirebaseFirestore.instance.collection('orders').add({
          'user_id': user?.uid ?? "tamu",
          'nama_penerima': _namaUser,
          'alamat':
              _alamatUser, // Menggunakan alamat yang mungkin sudah diedit user
          'no_hp':
              _nomorTelpon, // Menggunakan no hp yang mungkin sudah diedit user
          'tgl_pesanan': DateTime.now().toIso8601String(),
          'tgl_jemput': _tglJemput!.toIso8601String(),
          'metode_bayar': _selectedPaymentMethod,
          'total_harga': totalBayar,
          'status': "Menunggu Konfirmasi",
          'items': itemsJson,
        });

        Navigator.pop(context); // Tutup loading

        // C. BERSIHKAN KERANJANG
        orderStore.clearKeranjang();

        // D. NAVIGASI KE HISTORY
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
                builder: (context) => OnBoardingScreen(
                      // Ganti sesuai nama file onboarding kamu
                      showSuccessDialog: true,
                      initialIndex: 1,
                    )),
            (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Pembayaran dibatalkan"),
              backgroundColor: Colors.orange),
        );
      }
    } catch (e) {
      print("Error simpan ke firebase: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Gagal menyimpan pesanan: $e"),
            backgroundColor: Colors.red),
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
            // --- SECTION 1: ALAMAT ---
            Text("Alamat Penjemputan",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 8),

            GestureDetector(
              onTap: () =>
                  _alamatUser == "" ? _showEditDialog("Alamat", true) : null,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.location_on, color: Colors.blue, size: 28),
                    SizedBox(width: 10),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 4),
                          // MENAMPILKAN VARIABEL LOKAL
                          Text(
                            _alamatUser == ""
                                ? "Klik untuk mengatur alamat"
                                : _alamatUser,
                            style: TextStyle(
                                fontSize: 15, color: Colors.grey[700]),
                            textAlign: TextAlign.left,
                            softWrap: true,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // TOMBOL EDIT ALAMAT
                    IconButton(
                        onPressed: () {
                          // Panggil dialog edit alamat
                          _showEditDialog("Alamat", true);
                        },
                        icon: Icon(Icons.edit, color: Colors.blueAccent)),
                  ],
                ),
              ),
            ),

            SizedBox(height: 15),

            Text("Nomor Telpon",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 4),
            GestureDetector(
              onTap: () => _nomorTelpon == ""
                  ? _showEditDialog("Nomor Telepon", false)
                  : null,
              child: Container(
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
                      // MENAMPILKAN VARIABEL LOKAL
                      Expanded(
                          child: Text(
                        _nomorTelpon == ""
                            ? "Klik untuk mengatur nomor telepon"
                            : _nomorTelpon,
                        style: TextStyle(
                            fontSize: _nomorTelpon == "" ? 13 : 15,
                            color: Colors.grey[700],
                            letterSpacing: 1.8),
                      )),
                      // TOMBOL EDIT HP
                      IconButton(
                          onPressed: () {
                            // Panggil dialog edit HP
                            _showEditDialog("Nomor Telepon", false);
                          },
                          icon: Icon(Icons.edit, color: Colors.blueAccent)),
                    ],
                  )),
            ),

            SizedBox(height: 15),

            // --- SECTION 2: JADWAL JEMPUT (SAMA SEPERTI SEBELUMNYA) ---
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

            // ... Sisanya (Metode Bayar, List Item, Total) Tetap Sama ...
            // (Saya potong agar tidak kepanjangan, karena logika utamanya di atas)
            SizedBox(height: 15),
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

            // ... (Kode UI List Item dan Total Bayar paste di sini) ...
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
