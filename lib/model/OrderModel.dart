import 'package:laundry_service_app/model/ListBahan.dart'; // Import model bahan kamu

class OrderModel {
  String idTransaksi;     // ID Unik (misal: ORD-2023-001)
  String userId;          // Punya siapa?
  
  List<BahanModel> items; // DAFTAR BARANG YANG DIPILIH
  
  int totalHarga;
  String status;          // "Menunggu Kurir", "Dicuci", "Selesai"
  DateTime tglPesanan;
  DateTime tglPenjemputan; // User minta jemput kapan
  String alamatJemput;     // Alamat spesifik order ini

  OrderModel({
    required this.idTransaksi,
    required this.userId,
    required this.items,
    required this.totalHarga,
    required this.status,
    required this.tglPesanan,
    required this.tglPenjemputan,
    required this.alamatJemput,
  });
}