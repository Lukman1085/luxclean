import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nb_utils/nb_utils.dart';

// Pastikan import ini sesuai dengan struktur project kamu
import '../utils/LSColors.dart';
import '../utils/LSImages.dart';
import '../utils/LSWidgets.dart';
import 'package:laundry_service_app/screens/SignInScreen.dart';

class LSProfileFragment extends StatefulWidget {
  static String tag = '/LSProfileFragment';

  @override
  LSProfileFragmentState createState() => LSProfileFragmentState();
}

class LSProfileFragmentState extends State<LSProfileFragment> {
  // Variabel Data User
  User? currentUser = FirebaseAuth.instance.currentUser;
  String _nama = "Loading...";
  String _email = "Loading...";
  String _alamat = "Belum diatur";
  String _noHp = "Belum diatur";

  @override
  void initState() {
    super.initState();
    init();
    _loadUserData();
  }

  init() async {
    // Mengatur warna status bar agar transparan/menyatu dengan header biru
    setStatusBarColor(Colors.transparent);
  }

  // --- 1. LOAD DATA FIREBASE (Sama seperti sebelumnya) ---
  void _loadUserData() async {
    if (currentUser != null) {
      setState(() {
        _email = currentUser!.email ?? "No Email";
        _nama = currentUser!.displayName ?? "User Laundry";
      });

      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser!.uid)
            .get();

        if (userDoc.exists) {
          Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
          setState(() {
            _alamat = data['alamat'] ?? "Belum diatur";
            _noHp = data['no_hp'] ?? "Belum diatur";
            if (data['nama'] != null) _nama = data['nama'];
          });
        }
      } catch (e) {
        print("Error load profile: $e");
      }
    }
  }

  // --- 2. UPDATE DATA (Untuk Edit Nama) ---
  Future<void> _updateField(String field, String value) async {
    if (currentUser == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid)
          .set({
        field: value,
        'email': _email,
      }, SetOptions(merge: true));

      toast("Berhasil diperbarui!");
      _loadUserData();
    } catch (e) {
      toast("Gagal update: $e");
    }
  }

  // --- 3. DIALOG EDIT ---
  void _showEditDialog(String title, String fieldKey, String currentValue) {
    TextEditingController controller =
        TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Ubah $title"),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
                hintText: "Masukkan baru", border: OutlineInputBorder()),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: Text("Batal")),
            ElevatedButton(
              onPressed: () {
                _updateField(fieldKey, controller.text);
                Navigator.pop(context);
              },
              child: Text("Simpan"),
            )
          ],
        );
      },
    );
  }

  // --- 4. FUNGSI LOGOUT (VERSI FIX) ---
  void _handleLogout() {
    showConfirmDialogCustom(
      context,
      title: "Yakin ingin keluar?",
      dialogType: DialogType.DELETE,
      positiveText: "Ya, Keluar",
      negativeText: "Batal",
      primaryColor: Colors.red,

      // PERBAIKAN UTAMA DI SINI:
      // Logika logout dimasukkan langsung ke dalam onAccept
      onAccept: (c) async {
        await FirebaseAuth.instance.signOut();
        // Pindah ke Halaman Login & Hapus semua history
        SignInScreen().launch(context, isNewTask: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Warna background cream muda seperti di gambar
      backgroundColor: Color(0xFFFDF8F5),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ================= HEADER BIRU MELENGKUNG =================
            Container(
              width: context.width(),
              padding: EdgeInsets.only(
                  top: context.statusBarHeight + 20, bottom: 40),
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 9, 31,
                    91), // Warna Biru Tua (Sesuaikan dengan LSColorPrimary jika sama)
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  // Row untuk Tombol Back (Kiri Atas)
                  Row(
                    children: [
                      Container(
                        margin: EdgeInsets.only(left: 16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: IconButton(
                          icon:
                              Icon(Icons.arrow_back, color: Color(0xFF042478)),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ],
                  ),

                  // Foto Profil di Tengah
                  Container(
                    padding: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, color: Colors.white24),
                    child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: Colors.white),
                        child: currentUser?.photoURL != null
                            ? Image.network(currentUser!.photoURL!,
                                    height: 100, width: 100, fit: BoxFit.cover)
                                .cornerRadiusWithClipRRect(60)
                            : Image.asset(
                                'images/profile.png', // Langsung pakai string path
                                height: 100,
                                width: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  print("❌ Error loading image: $error");
                                  return CircleAvatar(
                                    radius: 50,
                                    backgroundColor: LSColorPrimary,
                                    child: Icon(Icons.person,
                                        size: 40, color: Colors.white),
                                  );
                                },
                              ).cornerRadiusWithClipRRect(60)),
                  ),
                  16.height,

                  // Nama User & Icon Edit
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_nama, style: boldTextStyle(color: white, size: 20)),
                      8.width,
                      Icon(Icons.edit, color: white, size: 18).onTap(() {
                        _showEditDialog("Nama Lengkap", "nama", _nama);
                      })
                    ],
                  ),
                  4.height,

                  // Nomor HP
                  Text(_noHp.isEmpty ? "+628xxxxxxxxxx" : _noHp,
                      style: primaryTextStyle(
                          color: white.withOpacity(0.8), size: 16)),
                ],
              ),
            ),

            // ================= MENU LIST BODY =================
            20.height,

            // Item 1: Alamat Tersimpan
            SettingItemWidget(
              title: "Alamat Tersimpan",
              titleTextStyle: boldTextStyle(size: 16),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: black),
              onTap: () {
                // Tambahkan navigasi ke halaman alamat, atau edit alamat
                _showEditDialog("Alamat", "alamat", _alamat);
              },
            ),
            Divider(
                height: 0, thickness: 1, color: Colors.grey.withOpacity(0.2)),

            // Item 2: Promo & Voucher Saya
            SettingItemWidget(
              title: "Promo & Voucher Saya",
              titleTextStyle: boldTextStyle(size: 16),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: black),
              onTap: () {
                toast("Fitur Promo belum tersedia");
              },
            ),
            Divider(
                height: 0, thickness: 1, color: Colors.grey.withOpacity(0.2)),

            // Item 3: Pengaturan
            SettingItemWidget(
              title: "Pengaturan",
              titleTextStyle: boldTextStyle(size: 16),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: black),
              onTap: () {
                // Disini bisa navigasi ke halaman Setting untuk Dark Mode dll
                toast("Buka Pengaturan");
              },
            ),
            Divider(
                height: 0, thickness: 1, color: Colors.grey.withOpacity(0.2)),

            // Item 4: Pusat Bantuan
            SettingItemWidget(
              title: "Pusat Bantuan",
              titleTextStyle: boldTextStyle(size: 16),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: black),
              onTap: () {
                toast("Hubungi CS");
              },
            ),

            // ================= TOMBOL KELUAR =================
            50.height,
            AppButton(
              text: "Keluar",
              color: Colors.red[700],
              textColor: white,
              width: context.width() * 0.85, // Lebar tombol 85% layar
              shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              onTap: () {
                _handleLogout();
              },
            ),
            30.height, // Jarak bawah agar tidak mepet
          ],
        ),
      ),
    );
  }
}
