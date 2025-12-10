import 'package:cloud_firestore/cloud_firestore.dart';

enum VoucherType { persen, nominal, gratisOngkir }

class VoucherModel {
  String id;
  String title;
  String desc;
  VoucherType type;
  int value;

  VoucherModel({
    required this.id,
    required this.title,
    required this.desc,
    required this.type,
    required this.value,
  });

  // 1. Convert Object ke JSON (Untuk Simpan ke Firebase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'desc': desc,
      'type': type.toString(), // Simpan enum sebagai text "VoucherType.persen"
      'value': value,
    };
  }

  // 2. Convert JSON ke Object (Untuk Baca dari Firebase)
  factory VoucherModel.fromMap(Map<String, dynamic> map) {
    // Helper: Cari enum yang cocok dengan text
    VoucherType getType(String str) {
      return VoucherType.values.firstWhere((e) => e.toString() == str,
          orElse: () => VoucherType.nominal);
    }

    return VoucherModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      desc: map['desc'] ?? '',
      type: getType(map['type'] ?? ''),
      value: map['value'] ?? 0,
    );
  }
}

// --- TEMPLATE VOUCHER (DEFAULT) ---
List<VoucherModel> defaultVouchers = [
  VoucherModel(
      id: "V1",
      title: "Diskon 10%",
      desc: "Welcome Bonus Pengguna Baru",
      type: VoucherType.persen,
      value: 10),
  VoucherModel(
      id: "V2",
      title: "Diskon 5%",
      desc: "Diskon tambahan spesial",
      type: VoucherType.persen,
      value: 5),
  VoucherModel(
      id: "V3",
      title: "Potongan Rp 5.000",
      desc: "Lumayan buat jajan",
      type: VoucherType.nominal,
      value: 5000),
  VoucherModel(
      id: "V4",
      title: "Gratis Ongkir",
      desc: "Bebas biaya kurir pertama",
      type: VoucherType.gratisOngkir,
      value: 0),
];
