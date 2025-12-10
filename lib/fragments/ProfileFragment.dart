import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nb_utils/nb_utils.dart';

// Import aset dan utils
import '../utils/LSColors.dart';

// Import Screen
import 'package:laundry_service_app/screens/SignInScreen.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';
import 'package:laundry_service_app/screens/MyVoucherScreen.dart';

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
    setStatusBarColor(Colors.transparent);
  }

  // --- 1. LOAD DATA FIREBASE ---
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
            _noHp = data['no_hp'] ?? "";
            if (data['nama'] != null) _nama = data['nama'];
          });
        }
      } catch (e) {
        print("Error load profile: $e");
      }
    }
  }

  // --- 2. UPDATE DATA ---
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
            keyboardType:
                fieldKey == "no_hp" ? TextInputType.phone : TextInputType.text,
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

  // --- 4. FUNGSI LOGOUT ---
  void _handleLogout() {
    showConfirmDialogCustom(
      context,
      title: "Yakin ingin keluar?",
      dialogType: DialogType.DELETE,
      positiveText: "Ya, Keluar",
      negativeText: "Batal",
      primaryColor: Colors.red,
      onAccept: (c) async {
        await FirebaseAuth.instance.signOut();
        SignInScreen().launch(context, isNewTask: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                color: Color.fromARGB(255, 9, 31, 91),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  // Row untuk Tombol Back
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
                            // 1. Cari parent (OnBoardingScreen) di pohon widget
                            final mainScreenState =
                                context.findAncestorStateOfType<
                                    OnBoardingScreenState>();

                            // 2. Perintahkan untuk pindah ke Tab 0 (Beranda)
                            mainScreenState?.changeTab(0);
                          },
                        ),
                      ),
                    ],
                  ),

                  // Foto Profil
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
                                'images/profile.png',
                                height: 100,
                                width: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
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

                  // --- PERBAIKAN: Nomor HP KINI BISA DIEDIT ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                          _noHp.isEmpty || _noHp == "Belum diatur"
                              ? "Belum ada nomor telepon"
                              : _noHp,
                          style: primaryTextStyle(
                              color: white.withOpacity(0.8), size: 16)),
                      8.width,
                      // Ikon Edit untuk Nomor HP
                      Icon(Icons.edit, color: white.withOpacity(0.8), size: 16)
                          .onTap(() {
                        _showEditDialog("Nomor Telepon", "no_hp", _noHp);
                      })
                    ],
                  ),
                ],
              ),
            ),

            // ================= MENU LIST BODY =================
            20.height,

            // Item 1: Alamat Tersimpan
            SettingItemWidget(
              title: "Alamat Tersimpan",
              titleTextStyle: boldTextStyle(size: 16),
              subTitle: _alamat,
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: black),
              onTap: () {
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
                // 2. NAVIGASI KE SCREEN VOUCHER
                MyVoucherScreen().launch(context);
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
              width: context.width() * 0.85,
              shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              onTap: () {
                _handleLogout();
              },
            ),
            30.height,
          ],
        ),
      ),
    );
  }
}
