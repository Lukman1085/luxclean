import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/ListBahan.dart';

class LaundryRepository {
  // Mengambil Data Menu secara Live
  Stream<List<PakaianCategory>> getMenuStream() {
    return FirebaseFirestore.instance
        .collection('menu_laundry')
        // Urutkan sesuai nama (Opsional)
        .orderBy('nama_kategori')
        .snapshots()
        .map((snapshot) {
      // Ubah data aneh Firebase menjadi List<PakaianCategory>
      return snapshot.docs.map((doc) {
        return PakaianCategory.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }
}
