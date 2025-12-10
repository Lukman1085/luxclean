import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:laundry_service_app/screens/SavedAddressesScreen.dart';
import 'package:nb_utils/nb_utils.dart';

// Import aset dan utils
import '../utils/LSColors.dart';

// Import Screen
import 'package:laundry_service_app/screens/SignInScreen.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';
import 'package:laundry_service_app/screens/MyVoucherScreen.dart';
import 'package:laundry_service_app/screens/EditProfileScreen.dart'; // Import Halaman Baru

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

  // --- 2. DIALOG EDIT ALAMAT ---
  // (Hanya untuk Alamat karena Edit Nama/HP pindah ke halaman baru)
  Future<void> _updateAlamat(String value) async {
    if (currentUser == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid)
          .set({
        'alamat': value,
      }, SetOptions(merge: true));

      toast("Alamat diperbarui!");
      _loadUserData();
    } catch (e) {
      toast("Gagal update: $e");
    }
  }

  void _showAlamatDialog(String currentValue) {
    TextEditingController controller =
        TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Ubah Alamat"),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
                hintText: "Masukkan alamat baru", border: OutlineInputBorder()),
            maxLines: 3, // Alamat biasanya panjang
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: Text("Batal")),
            ElevatedButton(
              onPressed: () {
                _updateAlamat(controller.text);
                Navigator.pop(context);
              },
              child: Text("Simpan"),
            )
          ],
        );
      },
    );
  }

  // --- 3. FUNGSI LOGOUT ---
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
      backgroundColor: context.scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Profil Saya",
            style: boldTextStyle(size: 18, color: white)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 80,
        leading: Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
          child: Container(
            decoration: BoxDecoration(
              color: white,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(Icons.arrow_back, color: LSColorPrimary, size: 20),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  finish(context);
                } else {
                  final mainScreenState =
                      context.findAncestorStateOfType<OnBoardingScreenState>();
                  mainScreenState?.changeTab(0);
                }
              },
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ================= HEADER BIRU MELENGKUNG =================
            Container(
              width: context.width(),
              padding: EdgeInsets.only(
                  top: context.statusBarHeight + 70, bottom: 40),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0C36A7),
                    Color(0xFF091F5B),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  // Foto Profil
                  Container(
                    padding: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, color: Colors.white24),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: white,
                      backgroundImage: currentUser?.photoURL != null
                          ? NetworkImage(currentUser!.photoURL!)
                          : null,
                      child: currentUser?.photoURL == null
                          ? Icon(Icons.person, size: 40, color: LSColorPrimary)
                          : null,
                    ),
                  ),
                  16.height,

                  // Nama User (HANYA TEKS)
                  Text(_nama, style: boldTextStyle(color: white, size: 20)),
                  4.height,

                  // Nomor HP (HANYA TEKS)
                  Text(
                    _noHp.isEmpty || _noHp == "Belum diatur"
                        ? "Belum ada nomor telepon"
                        : _noHp,
                    style: primaryTextStyle(
                        color: white.withOpacity(0.8), size: 14),
                  ),
                ],
              ),
            ),

            // ================= MENU LIST BODY =================
            20.height,

            // Item 1: Edit Profil (MEMBUKA HALAMAN BARU)
            SettingItemWidget(
              title: "Edit Profil",
              titleTextStyle: boldTextStyle(size: 16),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: black),
              onTap: () async {
                // Buka halaman EditProfileScreen dan tunggu balikan
                bool? result = await EditProfileScreen().launch(context);
                
                // Jika result true (ada data berubah), refresh data di sini
                if (result == true) {
                  _loadUserData();
                }
              },
            ),
            Divider(height: 0, thickness: 1, color: Colors.grey.withOpacity(0.2)),

            // Item 2: Alamat Tersimpan
            SettingItemWidget(
              title: "Alamat Saya",
              subTitle: _alamat,
              titleTextStyle: boldTextStyle(size: 16),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: black),
              onTap: () async{
                bool? result = await SavedAddressesScreen().launch(context);
              },
            ),
            Divider(height: 0, thickness: 1, color: Colors.grey.withOpacity(0.2)),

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