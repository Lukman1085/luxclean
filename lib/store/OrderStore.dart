import 'package:mobx/mobx.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/OrderModel.dart'; // Pastikan import model kamu
import '../model/ListBahan.dart'; // Pastikan import model bahan

part 'OrderStore.g.dart';

class OrderStore = _OrderStore with _$OrderStore;

abstract class _OrderStore with Store {
  
  // STATUS LOADING (Agar UI bisa muter-muter saat upload)
  @observable
  bool isUploading = false;

  @action
  Future<bool> simpanOrderKeFirebase(OrderModel order) async {
    isUploading = true; // Mulai loading
    
    try {
      // 1. Targetkan "Laci" bernama 'orders'
      CollectionReference dbOrders = FirebaseFirestore.instance.collection('orders');

      // 2. Siapkan Data (Ubah dari Object Dart menjadi JSON/Map)
      // Firestore hanya mengerti bahasa JSON (Map)
      Map<String, dynamic> dataJson = {
        'id_transaksi': order.idTransaksi,
        'user_id': order.userId,
        'total_harga': order.totalHarga,
        'status': order.status, // "Menunggu Kurir", dll
        'tgl_pesanan': order.tglPesanan.toIso8601String(), // Tanggal jadi teks
        'tgl_jemput': order.tglPenjemputan.toIso8601String(),
        'alamat_jemput': order.alamatJemput,
        
        // Simpan List Barang (Array)
        'items': order.items.map((item) {
          return {
            'nama': item.nama,
            'kategori': item.kategori,
            'harga': item.harga,
            'jumlah': item.jumlah,
            // 'foto': item.imagePath // Jika nanti sudah ada foto
          };
        }).toList(),
      };

      // 3. Simpan Dokumen dengan ID Transaksi sebagai Nama File
      await dbOrders.doc(order.idTransaksi).set(dataJson);

      print("✅ SUKSES: Data order ${order.idTransaksi} tersimpan!");
      isUploading = false;
      return true; // Beri kabar sukses

    } catch (e) {
      print("❌ ERROR: $e");
      isUploading = false;
      return false; // Beri kabar gagal
    }
  }
}