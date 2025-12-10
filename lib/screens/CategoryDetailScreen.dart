import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/model/ListBahan.dart'; // Import model kamu
import 'package:laundry_service_app/utils/LSColors.dart'; // Import warna
import 'package:intl/intl.dart';

class CategoryDetailScreen extends StatefulWidget {
  final PakaianCategory category;

  CategoryDetailScreen({required this.category});

  @override
  _CategoryDetailScreenState createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(widget.category.namaKategori, style: boldTextStyle(size: 18)),
        centerTitle: true,
        backgroundColor: white,
        elevation: 0,
        iconTheme: IconThemeData(color: black),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: widget.category.daftarBahan.length,
        itemBuilder: (context, index) {
          BahanModel item = widget.category.daftarBahan[index];

          return Container(
            margin: EdgeInsets.only(bottom: 20),
            decoration: boxDecorationRoundedWithShadow(16, backgroundColor: white),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. GAMBAR BAHAN (Full Width)
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.asset(
                    item.imagePath,
                    height: 180,
                    width: context.width(),
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) {
                      return Container(
                        height: 180,
                        color: Colors.grey[200],
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                              Text("Gambar tidak ditemukan", style: secondaryTextStyle()),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // 2. DETAIL INFORMASI
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item.nama, style: boldTextStyle(size: 18)),
                          Text(
                            "Rp ${NumberFormat.decimalPattern('id').format(item.harga)}",
                            style: boldTextStyle(color: LSColorPrimary, size: 16),
                          ),
                        ],
                      ),
                      8.height,
                      
                      // Label Penanganan
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.withOpacity(0.5))
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.info_outline, size: 14, color: Colors.orange),
                            6.width,
                            Text("Penanganan Khusus", style: secondaryTextStyle(color: Colors.orange, size: 12)),
                          ],
                        ),
                      ),
                      
                      12.height,
                      
                      // Deskripsi
                      Text("Deskripsi & Metode Cuci:", style: boldTextStyle(size: 14)),
                      4.height,
                      Text(
                        item.desc.isEmpty ? "Tidak ada deskripsi tersedia." : item.desc,
                        style: secondaryTextStyle(height: 1.5, size: 14),
                        textAlign: TextAlign.justify,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}