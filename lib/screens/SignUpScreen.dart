import 'package:flutter/material.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:laundry_service_app/utils/LSWidgets.dart';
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

  bool isLoading = false;

  void signUp() async {
    print("🚀 [1] Tombol Daftar ditekan");

    if (nameCont.text.isEmpty ||
        emailCont.text.isEmpty ||
        passCont.text.isEmpty) {
      toast("Semua kolom harus diisi");
      return;
    }

    setState(() => isLoading = true);

    try {
      print("🚀 [2] Mencoba membuat akun di Firebase Auth...");
      // 1. Buat Akun di Auth
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailCont.text.trim(),
        password: passCont.text.trim(),
      );
      print("✅ [3] Akun Auth berhasil dibuat! ID: ${userCredential.user!.uid}");

      // 2. Simpan Nama
      await userCredential.user!.updateDisplayName(nameCont.text);

      // 3. Simpan ke Firestore
      print("🚀 [4] Mencoba menyimpan data ke Firestore...");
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
      print("✅ [5] Data berhasil masuk Firestore!");

// --- 3. BERIKAN VOUCHER GRATIS (LOGIKA BARU) ---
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
      finish(context);
    } on FirebaseAuthException catch (e) {
      // INI AKAN MENANGKAP ERROR FIREBASE
      print("❌ [ERROR AUTH]: Kode: ${e.code} | Pesan: ${e.message}");

      String message = "Gagal Daftar";
      if (e.code == 'weak-password')
        message = "Password terlalu lemah (Min 6 karakter)";
      else if (e.code == 'email-already-in-use')
        message = "Email sudah terdaftar. Silakan Login.";
      else if (e.code == 'invalid-email') message = "Format email salah.";

      toast(message);
    } catch (e) {
      // INI ERROR LAIN (Misal Koneksi / Firestore)
      print("❌ [ERROR SISTEM]: $e");
      toast("Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget('Sign Up', center: true, color: context.cardColor),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            AppTextField(
              controller: nameCont,
              textFieldType: TextFieldType.NAME,
              decoration: inputDecoration(context, label: 'Full Name'),
            ),
            16.height,
            AppTextField(
              controller: emailCont,
              textFieldType: TextFieldType.EMAIL,
              decoration: inputDecoration(context, label: 'Email Address'),
            ),
            16.height,
            AppTextField(
              controller: passCont,
              textFieldType: TextFieldType.PASSWORD,
              decoration: inputDecoration(context, label: 'Password'),
            ),
            24.height,
            AppButton(
              text: isLoading ? "Mendaftar..." : "Sign Up",
              color: LSColorPrimary,
              textColor: white,
              width: context.width(),
              onTap: isLoading ? null : signUp,
            ),
          ],
        ),
      ),
    );
  }
}
