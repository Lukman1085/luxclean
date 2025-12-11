import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/model/ListBahan.dart';// Pastikan path benar
import 'PaymentSandboxScreen.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart'; // Ganti path sesuai strukturmu
import 'package:laundry_service_app/main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:laundry_service_app/utils/LSColors.dart';

import 'package:laundry_service_app/model/VoucherModel.dart';

import 'package:laundry_service_app/screens/FakePaymentsScreen/CODScreen.dart';
import 'package:laundry_service_app/screens/FakePaymentsScreen/QRISScreen.dart';
import 'package:laundry_service_app/screens/FakePaymentsScreen/VirtualAccountScreen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<BahanModel> itemsTerpilih;

  CheckoutScreen({required this.itemsTerpilih});

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  DateTime? _tglJemput;
  String? _selectedPaymentMethod;

  // Data User
  String _alamatUser = "Sedang memuat...";
  String _nomorTelpon = "Sedang memuat...";
  String _namaUser = "User";

  // --- LOGIKA BIAYA ---
  final int biayaAntar = 10000; // Biaya Kurir Wajib
  VoucherModel? _selectedVoucher; // Voucher yang sedang dipakai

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
            _alamatUser = data['alamat'] ?? "";
            _nomorTelpon = data['no_hp'] ?? "";
            _namaUser = data['nama'] ?? "User Tamu";
          });
        }
      } catch (e) {
        toast("Gagal load profil: $e");
      }
    }
  }

  // --- 2. EDIT ALAMAT/HP VIA DIALOG ---
  void _showEditDialog(String title, bool isAddress) {
    TextEditingController tempController = TextEditingController(
        text: (isAddress ? _alamatUser : _nomorTelpon) == "Sedang memuat..."
            ? ""
            : (isAddress ? _alamatUser : _nomorTelpon));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Ubah $title"),
          content: TextField(
            controller: tempController,
            maxLines: isAddress ? 3 : 1,
            keyboardType:
                isAddress ? TextInputType.multiline : TextInputType.phone,
            decoration: InputDecoration(
                hintText: "Masukkan baru", border: OutlineInputBorder()),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: Text("Batal")),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  if (isAddress)
                    _alamatUser = tempController.text;
                  else
                    _nomorTelpon = tempController.text;
                });
                Navigator.pop(context);
              },
              child: Text("Simpan"),
            )
          ],
        );
      },
    );
  }

  // --- 3. LOGIKA HITUNG HARGA ---

  // A. Total Harga Barang Saja
  int get subTotalBarang {
    int total = 0;
    for (var item in widget.itemsTerpilih) {
      total += (item.harga * item.jumlah);
    }
    return total;
  }

  // B. Hitung Diskon
  int get hitungDiskon {
    if (_selectedVoucher == null) return 0;

    switch (_selectedVoucher!.type) {
      case VoucherType.persen:
        // Hitung % dari harga barang
        return (subTotalBarang * _selectedVoucher!.value / 100).round();
      case VoucherType.nominal:
        // Potongan langsung 5000
        return _selectedVoucher!.value;
      case VoucherType.gratisOngkir:
        // Potong biaya antar
        return biayaAntar;
      default:
        return 0;
    }
  }

  // C. Grand Total (Barang + Ongkir - Diskon)
  int get grandTotal {
    int total = subTotalBarang + biayaAntar - hitungDiskon;
    return total < 0 ? 0 : total; // Mencegah minus
  }

  // --- 4. DIALOG PILIH VOUCHER ---
  // DIALOG PILIH VOUCHER (VERSI FIREBASE)
  void _showVoucherDialog() {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16),
          // Gunakan StreamBuilder untuk ambil voucher user real-time
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .collection('vouchers')
                .snapshots(),
            builder: (context, snapshot) {
              // 1. Loading
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              
              // 2. Data Kosong (Sudah terpakai semua)
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.sentiment_dissatisfied, size: 50, color: Colors.grey),
                      Text("Wah, voucher kamu sudah habis!", style: secondaryTextStyle()),
                    ],
                  ),
                );
              }

              // 3. Ada Data -> Convert jadi List<VoucherModel>
              List<VoucherModel> myVouchers = snapshot.data!.docs.map((doc) {
                return VoucherModel.fromMap(doc.data() as Map<String, dynamic>);
              }).toList();

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Pilih Voucher Kamu (${myVouchers.length})", style: boldTextStyle(size: 18)),
                  16.height,
                  Expanded(
                    child: ListView.builder(
                      itemCount: myVouchers.length,
                      itemBuilder: (ctx, index) {
                        VoucherModel voucher = myVouchers[index];
                        return Card(
                          elevation: 0,
                          color: Colors.blue.withOpacity(0.05),
                          margin: EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12), 
                            side: BorderSide(color: Colors.blue.withOpacity(0.3))
                          ),
                          child: ListTile(
                            leading: Icon(Icons.confirmation_number_outlined, color: Colors.blue),
                            title: Text(voucher.title, style: boldTextStyle(size: 14)),
                            subtitle: Text(voucher.desc, style: secondaryTextStyle(size: 12)),
                            trailing: Radio<String>( // Pakai ID sebagai value agar unik
                              value: voucher.id,
                              groupValue: _selectedVoucher?.id,
                              onChanged: (val) {
                                setState(() => _selectedVoucher = voucher);
                                Navigator.pop(context);
                                toast("Voucher diterapkan!");
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (_selectedVoucher != null)
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () {
                          setState(() => _selectedVoucher = null);
                          Navigator.pop(context);
                          toast("Voucher dilepas");
                        },
                        child: Text("Hapus Voucher", style: boldTextStyle(color: Colors.red)),
                      ),
                    )
                ],
              );
            },
          ),
        );
      },
    );
  }

  // --- 5. PROSES BAYAR ---
  void _lanjutKePembayaran() async {
    if (_alamatUser.isEmpty || _alamatUser.contains("memuat")) {
      toast("Isi alamat dulu");
      return;
    }
    if (_nomorTelpon.isEmpty || _nomorTelpon.contains("memuat")) {
      toast("Isi no telpon dulu");
      return;
    }
    if (_tglJemput == null) {
      toast("Pilih tanggal jemput");
      return;
    }
    if (_selectedPaymentMethod == null) {
      toast("Pilih metode bayar");
      return;
    }

    Widget targetScreen;

    // CEK METODE PEMBAYARAN
    if (_selectedPaymentMethod == "QRIS / E-Wallet") {
      targetScreen = PaymentQRISScreen(totalTagihan: grandTotal);
    } else if (_selectedPaymentMethod == "Transfer Bank (Virtual Account)") {
      targetScreen = PaymentVAScreen(totalTagihan: grandTotal);
    } else {
      // Tunai (COD)
      targetScreen = PaymentCODScreen(totalTagihan: grandTotal);
    }

    try {
      // NAVIGASI KE LAYAR YANG SESUAI
      final result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => targetScreen),
      );

      if (result == true) {
        showDialog(
            context: context,
            barrierDismissible: false,
            builder: (c) => Center(child: CircularProgressIndicator()));

        List<Map<String, dynamic>> itemsJson = widget.itemsTerpilih
            .map((item) => {
                  'nama': item.nama,
                  'harga': item.harga,
                  'jumlah': item.jumlah,
                  'kategori': item.kategori,
                  'imagePath': item.imagePath
                })
            .toList();

        await FirebaseFirestore.instance.collection('orders').add({
          // ... (Isi data order sama seperti sebelumnya)
          'user_id': FirebaseAuth.instance.currentUser?.uid ?? "tamu",
          'nama_penerima': _namaUser,
          'alamat': _alamatUser,
          'no_hp': _nomorTelpon,
          'tgl_pesanan': DateTime.now().toIso8601String(),
          'tgl_jemput': _tglJemput!.toIso8601String(),
          'metode_bayar': _selectedPaymentMethod,
          'subtotal': subTotalBarang,
          'biaya_antar': biayaAntar,
          'diskon': hitungDiskon,
          'voucher_name': _selectedVoucher?.title ?? "-",
          'total_harga': grandTotal,
          'status': "Menunggu Konfirmasi",
          'items': itemsJson,
        });

        if (_selectedVoucher != null) {
           await FirebaseFirestore.instance
               .collection('users')
               .doc(FirebaseAuth.instance.currentUser!.uid)
               .collection('vouchers')
               .doc(_selectedVoucher!.id) // Hapus berdasarkan ID Voucher (V1, V2...)
               .delete();
        }

        Navigator.pop(context); // Tutup loading
        orderStore.clearKeranjang();
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    OnBoardingScreen(showSuccessDialog: true, initialIndex: 1)),
            (route) => false);
      } else {
        toast("Pembayaran dibatalkan");
      }
    } catch (e) {
      toast("Error: $e");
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
    if (picked != null) setState(() => _tglJemput = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Ringkasan Pesanan", style: boldTextStyle(size: 18, color: LSColorPrimary)),
        centerTitle: true,
        backgroundColor: transparentColor,
        elevation: 0,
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
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- ALAMAT ---
            Text("Alamat Penjemputan", style: boldTextStyle(size: 16)),
            8.height,
            Container(
              padding: EdgeInsets.all(12),
              decoration: boxDecorationRoundedWithShadow(8,
                  backgroundColor: context.cardColor),
              child: Row(
                children: [
                  Icon(Icons.location_on, color: Colors.blue),
                  10.width,
                  Expanded(
                      child: Text(
                          _alamatUser.isEmpty
                              ? "Klik untuk isi alamat"
                              : _alamatUser,
                          style: primaryTextStyle(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis)),
                  IconButton(
                      icon: Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showEditDialog("Alamat", true))
                ],
              ),
            ).onTap(() => _showEditDialog("Alamat", true)),

            16.height,

            // --- NO HP ---
            Text("Nomor Telepon", style: boldTextStyle(size: 16)),
            8.height,
            Container(
              padding: EdgeInsets.all(12),
              decoration: boxDecorationRoundedWithShadow(8,
                  backgroundColor: context.cardColor),
              child: Row(
                children: [
                  Icon(Icons.phone, color: Colors.blue),
                  10.width,
                  Expanded(
                      child: Text(
                          _nomorTelpon.isEmpty
                              ? "Klik untuk isi nomor"
                              : _nomorTelpon,
                          style: primaryTextStyle())),
                  IconButton(
                      icon: Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showEditDialog("Nomor HP", false))
                ],
              ),
            ).onTap(() => _showEditDialog("Nomor HP", false)),

            16.height,

            // --- JADWAL ---
            Text("Jadwal Penjemputan", style: boldTextStyle(size: 16)),
            8.height,
            Container(
              padding: EdgeInsets.all(12),
              decoration: boxDecorationRoundedWithShadow(8,
                  backgroundColor: context.cardColor),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, color: Colors.blue),
                  10.width,
                  Text(
                      _tglJemput == null
                          ? "Pilih Tanggal"
                          : DateFormat('dd MMMM yyyy').format(_tglJemput!),
                      style: boldTextStyle()),
                  Spacer(),
                  Icon(Icons.arrow_drop_down)
                ],
              ),
            ).onTap(_pilihTanggal),

            16.height,

            // --- METODE BAYAR ---
            Text("Metode Pembayaran", style: boldTextStyle(size: 16)),
            8.height,
            Container(
              decoration: BoxDecoration(
                  color: context.cardColor,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8)),
              child: Column(
                  children: _listMetodeBayar
                      .map((m) => RadioListTile(
                          title: Text(m, style: primaryTextStyle(size: 14)),
                          value: m,
                          groupValue: _selectedPaymentMethod,
                          onChanged: (v) => setState(
                              () => _selectedPaymentMethod = v.toString())))
                      .toList()),
            ),

            16.height,

            // --- VOUCHER ---
            Text("Voucher & Diskon", style: boldTextStyle(size: 16)),
            8.height,
            Container(
              decoration: boxDecorationRoundedWithShadow(8,
                  backgroundColor: context.cardColor),
              child: ListTile(
                leading: Icon(Icons.confirmation_number,
                    color: context.primaryColor),
                title: Text(
                    _selectedVoucher != null
                        ? _selectedVoucher!.title
                        : "Pakai Voucher",
                    style: boldTextStyle(size: 14)),
                subtitle: Text(
                    _selectedVoucher != null
                        ? "Berhasil diterapkan"
                        : "Klik untuk pilih diskon",
                    style: secondaryTextStyle(size: 12)),
                trailing: Icon(Icons.arrow_forward_ios, size: 14),
                onTap: _showVoucherDialog,
              ),
            ),

            16.height,

            // --- DETAIL ITEM ---
            Text("Detail Item", style: boldTextStyle(size: 16)),
            8.height,
            Container(
              decoration: boxDecorationRoundedWithShadow(8,
                  backgroundColor: context.cardColor),
              child: ListView.builder(
                padding: EdgeInsets.all(16),
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: widget.itemsTerpilih.length,
                itemBuilder: (ctx, i) {
                  final item = widget.itemsTerpilih[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("${item.jumlah}x ${item.nama}",
                            style: primaryTextStyle()),
                        Text(
                            "Rp ${NumberFormat.decimalPattern('id').format(item.harga * item.jumlah)}",
                            style: boldTextStyle(size: 14)),
                      ],
                    ),
                  );
                },
              ),
            ),

            16.height,

            // --- RINCIAN BIAYA ---
            Text("Rincian Biaya", style: boldTextStyle(size: 16)),
            8.height,
            Container(
              padding: EdgeInsets.all(16),
              decoration: boxDecorationRoundedWithShadow(8,
                  backgroundColor: context.cardColor),
              child: Column(
                children: [
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Subtotal Layanan", style: secondaryTextStyle()),
                        Text(
                            "Rp ${NumberFormat.decimalPattern('id').format(subTotalBarang)}",
                            style: boldTextStyle(size: 14)),
                      ]),
                  8.height,
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Biaya Antar (Kurir)",
                            style: secondaryTextStyle()),
                        Text(
                            "Rp ${NumberFormat.decimalPattern('id').format(biayaAntar)}",
                            style: boldTextStyle(size: 14)),
                      ]),
                  if (hitungDiskon > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Diskon (${_selectedVoucher?.title})",
                                style: primaryTextStyle(color: Colors.green)),
                            Text(
                                "- Rp ${NumberFormat.decimalPattern('id').format(hitungDiskon)}",
                                style: boldTextStyle(color: Colors.green)),
                          ]),
                    ),
                  Divider(height: 24),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Total Bayar", style: boldTextStyle(size: 16)),
                        Text(
                            "Rp ${NumberFormat.decimalPattern('id').format(grandTotal)}",
                            style: boldTextStyle(
                                size: 20, color: context.primaryColor)),
                      ]),
                ],
              ),
            ),

            24.height,
            AppButton(
              text: "Bayar Sekarang",
              color: context.primaryColor,
              textColor: white,
              width: context.width(),
              onTap: _lanjutKePembayaran,
            ),
            30.height,
          ],
        ),
      ),
    );
  }
}
