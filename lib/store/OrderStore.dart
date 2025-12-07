import 'package:mobx/mobx.dart';
import '../model/ListBahan.dart';

part 'OrderStore.g.dart';

class OrderStore = _OrderStore with _$OrderStore;

abstract class _OrderStore with Store {
  
  @observable
  ObservableList<BahanModel> keranjang = ObservableList<BahanModel>();

  @action
  void tambahItem(BahanModel itemDariFirebase, String namaKategori) {
    // 1. Cari apakah barang sudah ada?
    int index = keranjang.indexWhere((element) => 
        element.nama == itemDariFirebase.nama && 
        element.kategori == namaKategori);

    if (index != -1) {
      // JIKA SUDAH ADA:
      // Kita TIDAK BOLEH cuma "item.jumlah++". MobX tidak akan tahu.
      // Kita harus BIKIN BARANG BARU (Clone) dengan jumlah + 1.
      var itemLama = keranjang[index];
      
      var itemBaru = BahanModel(
        nama: itemLama.nama,
        harga: itemLama.harga,
        imagePath: itemLama.imagePath,
        kategori: itemLama.kategori,
        desc: itemLama.desc,
        jumlah: itemLama.jumlah + 1, // <--- JUMLAH NAIK DI SINI
      );

      // TIMPA barang lama dengan barang baru. 
      // Karena "Objek Baru", MobX akan sadar ada perubahan.
      keranjang[index] = itemBaru;
      
    } else {
      // JIKA BELUM ADA: Buat baru
      BahanModel itemBaru = BahanModel(
        nama: itemDariFirebase.nama,
        harga: itemDariFirebase.harga,
        imagePath: itemDariFirebase.imagePath,
        kategori: namaKategori,
        desc: itemDariFirebase.desc,
        jumlah: 1,
      );
      keranjang.add(itemBaru);
    }
  }

  @action
  void kurangItem(String namaBarang, String namaKategori) {
    int index = keranjang.indexWhere((element) => 
        element.nama == namaBarang && 
        element.kategori == namaKategori);

    if (index != -1) {
      var itemLama = keranjang[index];

      if (itemLama.jumlah > 1) {
        // SAMA SEPERTI DI ATAS: Bikin Barang Baru dengan jumlah - 1
        var itemBaru = BahanModel(
          nama: itemLama.nama,
          harga: itemLama.harga,
          imagePath: itemLama.imagePath,
          kategori: itemLama.kategori,
          desc: itemLama.desc,
          jumlah: itemLama.jumlah - 1, // <--- JUMLAH TURUN DI SINI
        );

        // Timpa barang lama
        keranjang[index] = itemBaru;
        
      } else {
        // Kalau sisa 1, hapus dari list
        keranjang.removeAt(index);
      }
    }
  }

  @action
  void clearKeranjang() {
    keranjang.clear();
  }

  // Fungsi helper untuk UI
  int cekJumlah(String namaBarang, String namaKategori) {
    // Kita gunakan try-catch atau firstWhere orElse
    var found = keranjang.where((element) => 
      element.nama == namaBarang && element.kategori == namaKategori);
      
    if (found.isNotEmpty) {
      return found.first.jumlah;
    }
    return 0;
  }
}