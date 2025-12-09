import 'package:flutter/material.dart';
import 'package:laundry_service_app/components/PurchaseMoreScreen.dart';
import 'package:laundry_service_app/main.dart';
import 'package:laundry_service_app/utils/LSContstants.dart';
import 'package:nb_utils/nb_utils.dart';

import '../screens/LSReferScreen.dart';
import '../utils/LSColors.dart';
import '../utils/LSImages.dart';
import '../utils/LSWidgets.dart';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nb_utils/nb_utils.dart';
import '../utils/LSColors.dart';
import '../utils/LSImages.dart';
import '../utils/LSWidgets.dart';
// Ganti dengan halaman Login kamu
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

  bool isNotification = true;

  @override
  void initState() {
    super.initState();
    init();
    _loadUserData();
  }

  init() async {
    await 2.microseconds.delay;
    setStatusBarColor(Colors.transparent);
  }

  // --- 1. FUNGSI LOAD DATA DARI FIREBASE ---
  void _loadUserData() async {
    if (currentUser != null) {
      // Ambil data dasar dari Auth
      setState(() {
        _email = currentUser!.email ?? "No Email";
        _nama = currentUser!.displayName ?? "User Laundry";
      });

      // Ambil data detail (Alamat & HP) dari Firestore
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
            // Jika nama di firestore ada, pakai yang di firestore
            if (data['nama'] != null) _nama = data['nama']; 
          });
        }
      } catch (e) {
        print("Error load profile: $e");
      }
    } else {
      setState(() {
        _nama = "Tamu (Belum Login)";
        _email = "-";
      });
    }
  }

  // --- 2. FUNGSI UPDATE DATA ---
  Future<void> _updateField(String field, String value) async {
    if (currentUser == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid)
          .set({
        field: value,
        'email': _email, // Pastikan email tersimpan juga
      }, SetOptions(merge: true)); // Merge agar tidak menimpa field lain
      
      toast("Berhasil diperbarui!");
      _loadUserData(); // Refresh tampilan
    } catch (e) {
      toast("Gagal update: $e");
    }
  }

  // --- 3. DIALOG EDIT ---
  void _showEditDialog(String title, String fieldKey, String currentValue, {bool isAddress = false}) {
    TextEditingController controller = TextEditingController(text: currentValue);
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Ubah $title"),
          content: TextField(
            controller: controller,
            maxLines: isAddress ? 3 : 1,
            decoration: InputDecoration(
              hintText: "Masukkan $title baru",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Batal"),
            ),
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
  void _handleLogout() async {
    bool? confirm = await showConfirmDialog(
      context, 
      "Yakin ingin keluar?",
      positiveText: "Ya, Keluar",
      negativeText: "Batal"
    );

    if (confirm ?? false) {
      await FirebaseAuth.instance.signOut();
      // Pindah ke Halaman Login & Hapus semua history
      SignInScreen().launch(context, isNewTask: true); 
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget(
        "Profil",               
        color: LSColorPrimary,    
        textColor: white,         
        showBack: true,         
        elevation: 0,             
        center: true,            
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER PROFIL ---
            Stack(
              alignment: Alignment.centerLeft,
              children: [
                commonCacheImageWidget(LSProfileBg, 220,
                    width: context.width(), fit: BoxFit.cover),
                Container(
                  height: 220,
                  width: context.width(),
                  color: black.withValues(alpha: 0.65),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // FOTO PROFIL
                    Container(
                      height: 80,
                      width: 80,
                      padding: EdgeInsets.all(3),
                      decoration: boxDecorationWithRoundedCorners(
                          borderRadius: BorderRadius.circular(50)),
                      child: currentUser?.photoURL != null 
                        ? Image.network(currentUser!.photoURL!, fit: BoxFit.cover).cornerRadiusWithClipRRect(50)
                        : commonCacheImageWidget(LSProfile, 100, width: 100, fit: BoxFit.cover).cornerRadiusWithClipRRect(50),
                    ),
                    16.width,
                    // NAMA & LOKASI
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_nama,
                              style: boldTextStyle(size: 18, color: white)),
                          Text(_email, 
                              style: secondaryTextStyle(color: Colors.white70)),
                          8.height,
                          RichText(
                            text: TextSpan(
                              children: [
                                WidgetSpan(
                                  child: Icon(Icons.phone,
                                          color: white, size: 14)
                                      .paddingRight(4),
                                ),
                                TextSpan(
                                    text: _noHp.isEmpty ? "No HP Belum diatur" : _noHp,
                                    style: primaryTextStyle(color: white, size: 14)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ).paddingOnly(left: 16, right: 16).center()
              ],
            ),
            
            8.height,
            
            // --- MENU INFO AKUN ---
            Container(
              width: context.width(),
              decoration: boxDecorationRoundedWithShadow(8,
                  backgroundColor: context.cardColor),
              margin: EdgeInsets.all(8),
              child: Column(
                children: [
                  SettingItemWidget(
                      title: 'Edit Nama & Info',
                      subTitle: _nama, // Tampilkan nama saat ini
                      leading: Icon(LineIcons.user),
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: boxDecorationWithShadow(
                          borderRadius: BorderRadius.circular(8),
                          backgroundColor: context.cardColor),
                      onTap: () {
                        _showEditDialog("Nama Lengkap", "nama", _nama);
                      }),
                  SettingItemWidget(
                      title: 'Nomor Telepon',
                      subTitle: _noHp, // Tampilkan HP saat ini
                      leading: Icon(LineIcons.phone),
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: boxDecorationWithShadow(
                          borderRadius: BorderRadius.circular(8),
                          backgroundColor: context.cardColor),
                      onTap: () {
                        _showEditDialog("Nomor Telepon", "no_hp", _noHp);
                      }),
                  SettingItemWidget(
                      title: 'Alamat Utama',
                      subTitle: _alamat, // Tampilkan alamat saat ini
                      leading: Icon(LineIcons.map_pin),
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: boxDecorationWithShadow(
                          borderRadius: BorderRadius.circular(8),
                          backgroundColor: context.cardColor),
                      onTap: () {
                        _showEditDialog("Alamat Lengkap", "alamat", _alamat, isAddress: true);
                      }),
                ],
              ),
            ),

            Text('Pengaturan Aplikasi', style: secondaryTextStyle()).paddingAll(16),

            // --- MENU PENGATURAN LAIN ---
            Container(
              width: context.width(),
              decoration: boxDecorationRoundedWithShadow(8,
                  backgroundColor: context.cardColor),
              margin: EdgeInsets.all(8),
              child: Column(
                children: [
                  // Dark Mode Switch
                  Row(
                    children: [
                      appStore.isDarkModeOn
                          ? Icon(Icons.brightness_2)
                          : Icon(Icons.wb_sunny_rounded),
                      16.width,
                      Text('Tema Gelap / Terang', style: boldTextStyle()).expand(),
                      Switch(
                        value: appStore.isDarkModeOn,
                        activeColor: LSColorPrimary,
                        activeTrackColor: LSColorSecondary,
                        onChanged: (val) async {
                          appStore.toggleDarkMode(value: val);
                          await setValue(isDarkModeOnPref, val);
                        },
                      ),
                    ],
                  )
                  .paddingOnly(left: 16, top: 8, right: 16, bottom: 8),

                  SettingItemWidget(
                      title: 'Keluar (Log Out)',
                      leading: Icon(Icons.logout, color: Colors.red),
                      titleTextColor: Colors.red,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: boxDecorationWithShadow(
                          borderRadius: BorderRadius.circular(8),
                          backgroundColor: context.cardColor),
                      onTap: () {
                        _handleLogout();
                      }),
                ],
              ),
            ),
            SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}