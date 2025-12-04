class UserModel {
  String id;          // UID dari Firebase Auth
  String nama;
  String email;
  String noHp;        // Penting untuk kurir
  String alamatUtama; // Alamat penjemputan default

  UserModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.alamatUtama,
  });

  // Nanti tambahkan: factory UserModel.fromMap... untuk baca dari Firebase
}