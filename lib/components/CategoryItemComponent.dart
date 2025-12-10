import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/model/ListBahan.dart'; // Import Model PakaianCategory
import 'package:laundry_service_app/screens/CategoryDetailScreen.dart'; // Import Screen Detail

class CategoryItemComponent extends StatelessWidget {
  final PakaianCategory category;

  CategoryItemComponent({required this.category});

  @override
  Widget build(BuildContext context) {
    // 1. AMBIL GAMBAR DARI ITEM PERTAMA DI KATEGORI
    // Jika kategori punya isi, ambil gambar item pertama. Jika kosong, string kosong.
    String imagePath = category.daftarBahan.isNotEmpty
        ? category.daftarBahan[0].imagePath
        : "";

    // 2. HITUNG LEBAR (Agar muat 4 item sejajar)
    // Rumus: (Lebar Layar - Padding Kiri Kanan (32) - Spasi antar item (3x16)) / 4
    double itemWidth = (context.width() - 32 - 48) / 4;

    return Container(
      width: itemWidth,
      child: Column(
        children: [
          // --- KOTAK GAMBAR ---
          Container(
            height: itemWidth, // Tinggi sama dengan lebar (Kotak)
            width: itemWidth,
            padding:
                EdgeInsets.all(8), // Padding agar gambar tidak mepet pinggir
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 1,
                    offset: Offset(0, 5))
              ],
            ),
            child: imagePath.isNotEmpty
                ? Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback jika gambar error/tidak ketemu
                      return Icon(Icons.broken_image,
                          color: Colors.grey, size: 24);
                    },
                  )
                : Icon(Icons.category,
                    color: Colors.grey, size: 24), // Fallback jika list kosong
          ),

          8.height,

          // --- NAMA KATEGORI ---
          Text(
            category.namaKategori,
            style: boldTextStyle(size: 12),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ).onTap(() {
        // Efek tekan (Splash)
        CategoryDetailScreen(category: category).launch(context);
      }, borderRadius: BorderRadius.circular(16)),
    );
  }
}
