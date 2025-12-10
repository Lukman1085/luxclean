import 'dart:io'; // Import IO untuk File
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart'; // Import Storage
import 'package:image_picker/image_picker.dart'; // Import Image Picker
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  User? currentUser = FirebaseAuth.instance.currentUser;
  
  TextEditingController nameCont = TextEditingController();
  TextEditingController phoneCont = TextEditingController();
  
  bool isLoading = false;
  File? _imageFile; // Variabel untuk menyimpan file gambar yang dipilih

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    setStatusBarColor(white, statusBarIconBrightness: Brightness.dark);
    _loadCurrentData();
  }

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

  // --- FUNGSI AMBIL GAMBAR DARI GALERI ---
  Future<void> _pickImage() async {
    final ImagePicker _picker = ImagePicker();
    
    // Tampilkan Dialog Pilihan (Kamera / Galeri)
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Ambil dari Galeri'),
                onTap: () async {
                  final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                  if (image != null) {
                    setState(() {
                      _imageFile = File(image.path);
                    });
                  }
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_camera),
                title: Text('Ambil dari Kamera'),
                onTap: () async {
                  final XFile? image = await _picker.pickImage(source: ImageSource.camera);
                  if (image != null) {
                    setState(() {
                      _imageFile = File(image.path);
                    });
                  }
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveProfile() async {
    if (nameCont.text.isEmpty) { toast("Nama tidak boleh kosong"); return; }
    
    setState(() => isLoading = true);

    try {
      if (currentUser != null) {
        String? photoUrl = currentUser!.photoURL;

        // 1. JIKA ADA GAMBAR BARU, UPLOAD KE FIREBASE STORAGE
        if (_imageFile != null) {
          // Buat referensi path: profile_photos/UID.jpg
          final storageRef = FirebaseStorage.instance
              .ref()
              .child('profile_photos')
              .child('${currentUser!.uid}.jpg');

          // Upload File
          await storageRef.putFile(_imageFile!);
          
          // Ambil Link Download URL
          photoUrl = await storageRef.getDownloadURL();
        }

        // 2. UPDATE DISPLAY NAME & PHOTO URL DI AUTH
        await currentUser!.updateDisplayName(nameCont.text);
        if (photoUrl != null) {
          await currentUser!.updatePhotoURL(photoUrl);
        }

        // 3. UPDATE DATA DI FIRESTORE
        await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).set({
          'nama': nameCont.text,
          'no_hp': phoneCont.text,
          'photo_url': photoUrl, // Simpan link foto juga di database
          'updatedAt': DateTime.now().toString(),
        }, SetOptions(merge: true));

        toast("Profil berhasil diperbarui!");
        finish(context, true); 
      }
    } catch (e) {
      toast("Gagal menyimpan: $e");
    } finally {
      setState(() => isLoading = false);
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
                  mainScreenState?.changeTab(0); // Ganti tab di OnBoardingScreen jika perlu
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
                    // Logika Tampilan:
                    // 1. Jika User baru ambil foto (_imageFile ada) -> Tampilkan File Lokal
                    // 2. Jika tidak, Tampilkan Foto dari Firebase (currentUser.photoURL)
                    // 3. Jika tidak ada semua -> Tampilkan Icon Person
                    backgroundImage: _imageFile != null
                        ? FileImage(_imageFile!) as ImageProvider
                        : (currentUser?.photoURL != null
                            ? NetworkImage(currentUser!.photoURL!)
                            : null),
                    child: (_imageFile == null && currentUser?.photoURL == null)
                        ? Icon(Icons.person, size: 60, color: Colors.grey)
                        : null,
                  ),
                ),
                // Tombol Kamera Kecil
                GestureDetector(
                  onTap: _pickImage, // Panggil fungsi ambil gambar
                  child: Container(
                    margin: EdgeInsets.only(right: 4, bottom: 4),
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(color: LSColorPrimary, shape: BoxShape.circle, border: Border.all(color: white, width: 2)),
                    child: Icon(Icons.camera_alt, color: white, size: 16),
                  ),
                ),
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
              text: isLoading ? "Mengunggah..." : "Simpan Perubahan",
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