import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:laundry_service_app/model/VoucherModel.dart';

class SignUpScreen extends StatefulWidget {
  @override
  SignUpScreenState createState() => SignUpScreenState();
}

class SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController nameCont = TextEditingController();
  final TextEditingController emailCont = TextEditingController();
  final TextEditingController passCont = TextEditingController();
  final TextEditingController confirmPassCont = TextEditingController();

  bool isLoading = false;

  // --- VARIABLE ERROR UNTUK MASING-MASING KOLOM ---
  String? nameError;
  String? emailError;
  String? passError;
  String? confirmError;

  // --- Warna Desain ---
  final Color creamBgColor = Color(0xFFF8F5F0);
  final Color navyColor = Color(0xFF0C1D50);
  final Color lightBlueCircle = Color(0xFFDCE6F5);

  void signUp() async {
    // 1. Reset semua error jadi null (bersih) sebelum pengecekan baru
    setState(() {
      nameError = null;
      emailError = null;
      passError = null;
      confirmError = null;
    });

    bool isValid = true;

    // 2. Cek Validasi Satu per Satu
    
    // Cek Email
    if (emailCont.text.isEmpty) {
      setState(() => emailError = "Email wajib diisi");
      isValid = false;
    } else if (!emailCont.text.contains('@')) {
      setState(() => emailError = "Format email tidak valid");
      isValid = false;
    }

    // Cek Nama
    if (nameCont.text.isEmpty) {
      setState(() => nameError = "Username wajib diisi");
      isValid = false;
    }

    // Cek Password
    if (passCont.text.isEmpty) {
      setState(() => passError = "Password wajib diisi");
      isValid = false;
    } else if (passCont.text.length < 6) {
      setState(() => passError = "Minimal 6 karakter");
      isValid = false;
    }

    // Cek Konfirmasi Password
    
    if (confirmPassCont.text.isEmpty) {
      // Jika kolom kosong
      setState(() => confirmError = "Konfirmasi password wajib diisi");
      isValid = false;
    } else if (passCont.text != confirmPassCont.text) { 
      // Jika isi password tidak sama dengan konfirmasi
      setState(() => confirmError = "Password tidak cocok!"); 
      isValid = false;
    }

    // Jika ada satu saja yang tidak valid, hentikan proses
    if (!isValid) return;

    // --- JIKA SEMUA VALID, LANJUT KE FIREBASE ---
    setState(() => isLoading = true);

    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailCont.text.trim(),
        password: passCont.text.trim(),
      );

      await userCredential.user!.updateDisplayName(nameCont.text);

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
        'nama': nameCont.text,
        'email': emailCont.text,
        'alamat': "",
        'no_hp': "",
        'created_at': DateTime.now().toIso8601String(),
      });

      // --- Masukkan Logika Voucher Batch Anda Disini ---
        // Kita pakai 'Batch' agar proses simpan 4 voucher terjadi sekaligus (Cepat)
      WriteBatch batch = FirebaseFirestore.instance.batch();
      
      // Referensi koleksi 'vouchers' milik user ini
      CollectionReference voucherRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .collection('vouchers');

      // Loop semua voucher default dan masukkan ke batch
      for (var voucher in defaultVouchers) {
        // Kita buat Dokumen baru dengan ID voucher (V1, V2, dst)
        DocumentReference docRef = voucherRef.doc(voucher.id);
        batch.set(docRef, voucher.toMap());
      }

      // Jalankan simpan batch
      await batch.commit();
      // ------------------------------------------------

      toast("Akun Berhasil Dibuat! Voucher telah ditambahkan.");
      
      finish(context); // Sukses, tutup halaman

    } on FirebaseAuthException catch (e) {
      // Error dari Firebase kita masukkan ke field yang relevan
      if (e.code == 'email-already-in-use') {
        setState(() => emailError = "Email sudah terdaftar");
      } else if (e.code == 'weak-password') {
        setState(() => passError = "Password terlalu lemah");
      } else {
        toast("Gagal: ${e.message}");
      }
    } catch (e) {
      toast("Error Sistem: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  // Helper diperbarui: Menambahkan parameter 'errorText'
  InputDecoration _buildInputDecoration(String label, {String? errorText}) {
    return InputDecoration(
      contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      labelText: label,
      labelStyle: TextStyle(color: navyColor.withOpacity(0.7)),
      
      // Bagian Error Text (Ini yang menampilkan pesan merah di bawah kolom)
      errorText: errorText, 
      errorStyle: TextStyle(color: Colors.redAccent, fontSize: 12),
      
      filled: true,
      fillColor: Colors.transparent,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: navyColor.withOpacity(0.4), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: navyColor, width: 1.5),
      ),
      // Style Border saat Error (Warna Merah)
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: Colors.redAccent, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamBgColor,
      body: Stack(
        children: [
          // Background Decoration
          Positioned(
            top: -50, left: -50,
            child: Container(
              width: 250, height: 250,
              decoration: BoxDecoration(color: lightBlueCircle.withOpacity(0.5), shape: BoxShape.circle),
            ),
          ),
          Positioned(
            top: 50, left: 80,
            child: Container(
              width: 150, height: 150,
              decoration: BoxDecoration(color: lightBlueCircle.withOpacity(0.8), shape: BoxShape.circle),
            ),
          ),

          SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                60.height,
                Text(
                  'Luxclean',
                  style: TextStyle(fontFamily: 'Pacifico', fontSize: 42, color: Color(0xFF6DA7D9), fontWeight: FontWeight.bold),
                ),
                40.height,

                // 1. INPUT EMAIL (Pass emailError disini)
                AppTextField(
                  controller: emailCont,
                  textFieldType: TextFieldType.EMAIL,
                  decoration: _buildInputDecoration('Email', errorText: emailError),
                  cursorColor: navyColor,
                  onChanged: (val) {
                    // Opsional: Hilangkan error saat user mulai mengetik
                    if (emailError != null) setState(() => emailError = null);
                  },
                ),
                16.height,

                // 2. INPUT USERNAME (Pass nameError disini)
                AppTextField(
                  controller: nameCont,
                  textFieldType: TextFieldType.NAME,
                  decoration: _buildInputDecoration('Username', errorText: nameError),
                  cursorColor: navyColor,
                  onChanged: (val) {
                    if (nameError != null) setState(() => nameError = null);
                  },
                ),
                16.height,

                // 3. INPUT PASSWORD (Pass passError disini)
                AppTextField(
                  controller: passCont,
                  textFieldType: TextFieldType.PASSWORD,
                  decoration: _buildInputDecoration('Password', errorText: passError),
                  suffixIconColor: navyColor,
                  cursorColor: navyColor,
                  onChanged: (val) {
                    if (passError != null) setState(() => passError = null);
                  },
                ),
                16.height,

                // 4. INPUT KONFIRMASI (Pass confirmError disini)
                AppTextField(
                  controller: confirmPassCont,
                  textFieldType: TextFieldType.PASSWORD,
                  decoration: _buildInputDecoration('Konfirmasi Password', errorText: confirmError),
                  suffixIconColor: navyColor,
                  cursorColor: navyColor,
                  onChanged: (val) {
                    if (confirmError != null) setState(() => confirmError = null);
                  },
                ),

                30.height,

                AppButton(
                  text: isLoading ? "Memproses..." : "Daftar",
                  color: navyColor,
                  textColor: Colors.white,
                  width: context.width(),
                  shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  onTap: isLoading ? null : signUp,
                  elevation: 0,
                ),

                30.height,
                Divider(color: Colors.grey[300], thickness: 1),
                30.height,

                Text("Sudah punya akun?", style: secondaryTextStyle(size: 16)),
                16.height,

                AppButton(
                  text: "Masuk",
                  color: navyColor,
                  textColor: Colors.white,
                  width: context.width(),
                  shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  onTap: () => finish(context),
                  elevation: 0,
                ),
                20.height,
              ],
            ),
          ),
        ],
      ),
    );
  }
}