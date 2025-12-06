import 'package:laundry_service_app/model/OrderModel.dart';
import 'package:laundry_service_app/model/ListBahan.dart';
// Letakkan ini di file yang sama dengan variabel 'dataLaundry' kamu
// Atau import 'dataLaundry' ke CheckoutScreen lalu taruh fungsi ini di sana

void resetKeranjangBelanja() {
  // Loop semua kategori (Jas, Celana, dll)
  for (var category in dataLaundry) {
    // Loop semua item di dalam kategori tersebut
    for (var item in category.daftarBahan) {
      // SETEL ULANG KE 0
      item.jumlah = 0;
    }
  }
  print("Keranjang berhasil dikosongkan!");
}
