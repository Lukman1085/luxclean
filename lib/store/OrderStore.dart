import 'package:mobx/mobx.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/OrderModel.dart'; // Pastikan import model kamu
import '../model/ListBahan.dart'; // Pastikan import model bahan

part 'OrderStore.g.dart';

class OrderStore = _OrderStore with _$OrderStore;

abstract class _OrderStore with Store {
  // 1. INI KERANJANG BELANJA KITA
  @observable
  ObservableList<BahanModel> keranjang = ObservableList<BahanModel>();

  // STATUS LOADING (Agar UI bisa muter-muter saat upload)
  @observable
  bool isUploading = false;

  @action
  Future<bool> simpanOrderKeFirebase(OrderModel order) async {
    isUploading = true; // Mulai loading

    try {
      // 1. Targetkan "Laci" bernama 'orders'
      CollectionReference dbOrders =
          FirebaseFirestore.instance.collection('orders');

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

  // 2. FUNGSI TAMBAH (+)
  @action
  void tambahItem(BahanModel itemDariFirebase, String namaKategori) {
    // Cek apakah barang ini sudah ada di keranjang?
    int index = keranjang.indexWhere((element) =>
        element.nama == itemDariFirebase.nama &&
        element.kategori == namaKategori);

    if (index != -1) {
      // JIKA SUDAH ADA: Tambah jumlahnya
      keranjang[index].jumlah++;

      // Trik agar MobX mendeteksi perubahan di dalam list object
      keranjang[index] = keranjang[index];
    } else {
      // JIKA BELUM ADA: Masukkan ke keranjang
      // Kita harus bikin object baru agar tidak mengganggu data asli Firebase
      BahanModel itemBaru = BahanModel(
          nama: itemDariFirebase.nama,
          harga: itemDariFirebase.harga,
          imagePath: itemDariFirebase.imagePath,
          jumlah: 1, // Mulai dari 1
          kategori: namaKategori);
      keranjang.add(itemBaru);
    }
  }

  // 3. FUNGSI KURANG (-)
  @action
  void kurangItem(String namaBarang, String namaKategori) {
    int index = keranjang.indexWhere((element) =>
        element.nama == namaBarang && element.kategori == namaKategori);

    if (index != -1) {
      if (keranjang[index].jumlah > 1) {
        keranjang[index].jumlah--;
        keranjang[index] = keranjang[index]; // Trigger update
      } else {
        // Jika sisa 1 dan dikurang, hapus dari keranjang
        keranjang.removeAt(index);
      }
    }
  }

  // 4. FUNGSI CEK JUMLAH (Untuk UI)
  // Fungsi ini dipanggil oleh UI untuk menampilkan angka di tengah tombol +/-
  int cekJumlah(String namaBarang, String namaKategori) {
    var item = keranjang.firstWhere(
        (element) =>
            element.nama == namaBarang && element.kategori == namaKategori,
        // Jika tidak ketemu, kembalikan dummy dengan jumlah 0
        orElse: () => BahanModel(nama: "", harga: 0, imagePath: "", jumlah: 0));
    return item.jumlah;
  }

  // 5. TOTAL HARGA (Opsional, buat info di bawah layar)
  @computed
  int get totalHargaKeranjang {
    int total = 0;
    for (var item in keranjang) {
      total += (item.harga * item.jumlah);
    }
    return total;
  }
}
