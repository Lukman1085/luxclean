import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  User? currentUser = FirebaseAuth.instance.currentUser;
  
  // Controller untuk input teks
  TextEditingController nameCont = TextEditingController();
  TextEditingController phoneCont = TextEditingController();
  
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    setStatusBarColor(white, statusBarIconBrightness: Brightness.dark);
    _loadCurrentData();
  }

  // Ambil data lama untuk diisi ke text field
  void _loadCurrentData() async {
    if (currentUser != null) {
      nameCont.text = currentUser!.displayName ?? "";
      
      var doc = await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).get();
      if (doc.exists) {
        setState(() {
          phoneCont.text = doc['no_hp'] ?? "";
          if (doc['nama'] != null) nameCont.text = doc['nama'];
        });
      }
    }
  }

  // Fungsi Simpan Perubahan
  Future<void> _saveProfile() async {
    setState(() {
      isLoading = true;
    });

    try {
      if (currentUser != null) {
        // 1. Update Display Name di Auth (Login Data)
        await currentUser!.updateDisplayName(nameCont.text);

        // 2. Update Data di Firestore (Database)
        await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).set({
          'nama': nameCont.text,
          'no_hp': phoneCont.text,
          'updatedAt': DateTime.now().toString(),
        }, SetOptions(merge: true));

        // 3. Update Foto (LOGIKA UPLOAD FOTO DISINI)
        // Jika kamu pakai image_picker & firebase_storage, masukkan kodenya di sini.

        toast("Profil berhasil diperbarui!");
        finish(context, true); // Kembali ke halaman sebelumnya dengan sinyal 'true'
      }
    } catch (e) {
      toast("Gagal menyimpan: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: transparentColor,
        elevation: 0,
        centerTitle: true,
        title: Text("Edit Profil", style: boldTextStyle(size: 18)),
        leadingWidth: 80, 

        leading: Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 8.0), 
          child: Container(
            decoration: BoxDecoration(
              color: LSColorPrimary,
              shape: BoxShape.circle,
              boxShadow: defaultBoxShadow(blurRadius: 5),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(Icons.arrow_back, color: white, size: 20),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  finish(context);
                } else {
                  final mainScreenState = context.findAncestorStateOfType<OnBoardingScreenState>();
                  mainScreenState?.changeTab(0);
                }
              },
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            20.height,
            // --- BAGIAN EDIT FOTO ---
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1)),
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[100],
                    backgroundImage: currentUser?.photoURL != null
                        ? NetworkImage(currentUser!.photoURL!)
                        : null,
                    child: currentUser?.photoURL == null
                        ? Icon(Icons.person, size: 60, color: Colors.grey)
                        : null,
                  ),
                ),
                // Tombol Kamera Kecil
                Container(
                  margin: EdgeInsets.only(right: 4, bottom: 4),
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(color: LSColorPrimary, shape: BoxShape.circle, border: Border.all(color: white, width: 2)),
                  child: Icon(Icons.camera_alt, color: white, size: 16),
                ).onTap(() {
                  toast("Fitur ganti foto butuh package image_picker");
                  // Disini panggil fungsi _pickImage();
                }),
              ],
            ),
            30.height,

            // --- FORM INPUT ---
            AppTextField(
              controller: nameCont,
              textFieldType: TextFieldType.NAME,
              decoration: InputDecoration(
                labelText: "Nama Lengkap",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            20.height,
            AppTextField(
              controller: phoneCont,
              textFieldType: TextFieldType.PHONE,
              decoration: InputDecoration(
                labelText: "Nomor Telepon",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                prefixIcon: Icon(Icons.phone_iphone),
              ),
            ),
            
            40.height,

            // --- TOMBOL SIMPAN ---
            AppButton(
              text: isLoading ? "Menyimpan..." : "Simpan Perubahan",
              color: LSColorPrimary,
              textColor: white,
              width: context.width(),
              shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              onTap: isLoading ? null : _saveProfile,
            ),
          ],
        ),
      ),
    );
  }
}