import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart'; // Pastikan nb_utils diupdate
import 'package:laundry_service_app/screens/OnBoardingScreen.dart'; 
import 'package:laundry_service_app/utils/LSColors.dart'; 

class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  OrderDetailScreen({required this.orderId});

  @override
  _OrderDetailScreenState createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  // Variabel untuk Rating
  double _rating = 5.0;
  TextEditingController _reviewController = TextEditingController();
  bool _isSubmittingReview = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    setStatusBarColor(context.primaryColor);
  }

  // --- FUNGSI KIRIM ULASAN ---
  Future<void> _submitReview() async {
    if (_reviewController.text.isEmpty) {
      toast("Tuliskan ulasan singkat ya!");
      return;
    }

    setState(() => _isSubmittingReview = true);

    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .update({
        'rating': _rating,
        'review': _reviewController.text,
        'hasReviewed': true, 
        'reviewedAt': FieldValue.serverTimestamp(),
      });

      toast("Terima kasih atas ulasan Anda!");
    } catch (e) {
      toast("Gagal mengirim ulasan: $e");
    } finally {
      setState(() => _isSubmittingReview = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Detail Pesanan", style: boldTextStyle(size: 18, color: LSColorPrimary)),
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
      
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .doc(widget.orderId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || !snapshot.data!.exists)
            return Center(child: Text("Pesanan tidak ditemukan", style: secondaryTextStyle()));

          Map<String, dynamic> data = snapshot.data!.data() as Map<String, dynamic>;

          // Ambil Data
          String status = data['status'] ?? "-";
          bool hasReviewed = data['hasReviewed'] ?? false;
          var tglJemput = data['tgl_jemput'] != null
              ? DateFormat('dd MMM yyyy').format(DateTime.parse(data['tgl_jemput']))
              : "-";
          List items = data['items'] ?? [];
          int totalHarga = data['total_harga'] ?? 0;

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. KARTU HEADER ID (PALING ATAS) ---
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: boxDecorationRoundedWithShadow(12, backgroundColor: context.cardColor),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Order ID", style: secondaryTextStyle()),
                          Text("#${widget.orderId.toUpperCase().substring(0, 8)}", style: boldTextStyle(color: context.primaryColor)),
                        ],
                      ),
                      8.height,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Status", style: secondaryTextStyle()),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: context.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                            child: Text(status, style: boldTextStyle(size: 12, color: context.primaryColor)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                20.height,

                // --- 2. FITUR RATING (PINDAH KE SINI: SETELAH HEADER) ---
                // Hanya muncul jika status "Selesai"
                if (status == "Selesai") ...[
                  Text("Penilaian Pesanan", style: boldTextStyle(size: 16)).paddingLeft(4),
                  12.height,
                  Container(
                    width: context.width(),
                    padding: EdgeInsets.all(16),
                    decoration: boxDecorationRoundedWithShadow(12, backgroundColor: context.cardColor),
                    child: hasReviewed 
                    // SUDAH REVIEW
                    ? Column(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 40),
                          8.height,
                          Text("Terima kasih atas penilaian Anda!", style: boldTextStyle()),
                          16.height,
                          RatingBarWidget(
                            rating: (data['rating'] ?? 5.0).toDouble(),
                            itemCount: 5,
                            size: 24,
                            disable: true,
                            activeColor: Colors.amber,
                            onRatingChanged: (val) {}, 
                          ),
                          12.height,
                          Text(
                            '"${data['review'] ?? "-"}"',
                            style: secondaryTextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      )
                    // BELUM REVIEW
                    : Column(
                        children: [
                          Text("Bagaimana layanan kami?", style: secondaryTextStyle()),
                          16.height,
                          RatingBarWidget(
                            rating: _rating,
                            itemCount: 5,
                            size: 32,
                            activeColor: Colors.amber,
                            onRatingChanged: (rating) {
                              setState(() => _rating = rating);
                            },
                          ),
                          24.height,
                          AppTextField(
                            controller: _reviewController,
                            textFieldType: TextFieldType.MULTILINE,
                            decoration: InputDecoration(
                              hintText: "Tuliskan pengalaman Anda...",
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              contentPadding: EdgeInsets.all(12),
                            ),
                            maxLines: 3,
                          ),
                          24.height,
                          AppButton(
                            text: _isSubmittingReview ? "Mengirim..." : "Kirim Penilaian",
                            width: context.width(),
                            color: LSColorPrimary,
                            textColor: white,
                            onTap: _isSubmittingReview ? null : _submitReview,
                          )
                        ],
                      ),
                  ),
                  24.height,
                ],

                // --- 3. KARTU INFORMASI PENGIRIMAN ---
                Text("Informasi Pengiriman", style: boldTextStyle(size: 16)).paddingLeft(4),
                12.height,
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: boxDecorationRoundedWithShadow(12, backgroundColor: context.cardColor),
                  child: Column(
                    children: [
                      _buildInfoRow(Icons.person_outline, "Penerima", data['nama_penerima'] ?? 'User'),
                      Divider(height: 24),
                      _buildInfoRow(Icons.phone_android, "Nomor HP", data['no_hp'] ?? '-'),
                      Divider(height: 24),
                      _buildInfoRow(Icons.map_outlined, "Alamat Jemput", data['alamat'] ?? '-'),
                      Divider(height: 24),
                      _buildInfoRow(Icons.event_available, "Jadwal Jemput", tglJemput),
                    ],
                  ),
                ),
                24.height,

                // --- 4. KARTU RINCIAN ITEM (DIKEMBALIKAN) ---
                Text("Rincian Item", style: boldTextStyle(size: 16)).paddingLeft(4),
                12.height,
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: boxDecorationRoundedWithShadow(12, backgroundColor: context.cardColor),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => Divider(height: 24),
                    itemBuilder: (context, index) {
                      var item = items[index];
                      // Konversi tipe data aman (jaga-jaga integer/double)
                      int hargaItem = (item['harga'] ?? 0).toInt();
                      int jumlahItem = (item['jumlah'] ?? 0).toInt();

                      return Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(color: context.primaryColor.withOpacity(0.05), borderRadius: BorderRadius.circular(8)),
                            child: Icon(Icons.shopping_bag_outlined, color: context.primaryColor, size: 20),
                          ),
                          12.width,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['nama'] ?? "-", style: boldTextStyle(size: 14)),
                              Text("${item['kategori'] ?? "-"}", style: secondaryTextStyle(size: 12)),
                            ],
                          ).expand(),
                          Text("$jumlahItem x ", style: secondaryTextStyle()),
                          Text(
                            "Rp ${NumberFormat.decimalPattern('id').format(hargaItem)}",
                            style: boldTextStyle(size: 14),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                24.height,

                // --- 5. KARTU RINGKASAN PEMBAYARAN (DIKEMBALIKAN) ---
                Text("Ringkasan Pembayaran", style: boldTextStyle(size: 16)).paddingLeft(4),
                12.height,
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: boxDecorationRoundedWithShadow(12, backgroundColor: context.cardColor),
                  child: Column(
                    children: [
                      _buildPaymentRow("Metode Bayar", data['metode_bayar'] ?? '-'),
                      _buildPaymentRow("Subtotal", "Rp ${NumberFormat.decimalPattern('id').format(totalHarga)}"),
                      _buildPaymentRow("Biaya Antar", "Gratis", isGreen: true),
                      Divider(height: 24, thickness: 1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Total Bayar", style: boldTextStyle(size: 16)),
                          Text(
                            "Rp ${NumberFormat.decimalPattern('id').format(totalHarga)}",
                            style: boldTextStyle(size: 18, color: Colors.green),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                40.height,
              ],
            ),
          );
        },
      ),
    );
  }

  // --- HELPER WIDGETS ---
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: context.primaryColor),
        12.width,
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

  Widget _buildPaymentRow(String label, String value, {bool isGreen = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: secondaryTextStyle()),
          Text(value, style: boldTextStyle(size: 14, color: isGreen ? Colors.green : null)),
        ],
      ),
    );
  }
}