import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/LSImages.dart';

class ForgotPasswordScreen extends StatefulWidget {
  @override
  ForgotPasswordScreenState createState() => ForgotPasswordScreenState();
}

class ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController emailCont = TextEditingController();
  bool isLoading = false;
  String? emailError;

  // --- WARNA TEMA (Konsisten) ---
  final Color creamBgColor = Color(0xFFF8F5F0);
  final Color navyColor = Color(0xFF0C1D50);
  final Color lightBlueCircle = Color(0xFFDCE6F5);

  // Fungsi Reset Password Firebase
  void resetPassword() async {
    setState(() => emailError = null);

    if (emailCont.text.isEmpty) {
      setState(() => emailError = "Email wajib diisi");
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: emailCont.text.trim(),
      );

      // Sukses
      toastLong("Link reset password telah dikirim ke email Anda.");
      finish(context); // Kembali ke halaman Login

    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        setState(() => emailError = "Email tidak terdaftar");
      } else if (e.code == 'invalid-email') {
        setState(() => emailError = "Format email salah");
      } else {
        toast("Gagal: ${e.message}");
      }
    } catch (e) {
      toast("Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  // Input Decoration (Rounded Style)
  InputDecoration _buildInputDecoration(String label, {String? errorText}) {
    return InputDecoration(
      contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      labelText: label,
      labelStyle: TextStyle(color: navyColor.withOpacity(0.7)),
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
          // --- 1. Background Circles ---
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

          // --- 2. Konten Utama ---
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                60.height,

                // Logo Luxclean
                Text(
                  'Luxclean',
                  style: TextStyle(
                    fontFamily: 'Cursive', 
                    fontSize: 42, 
                    color: Color(0xFF6DA7D9), 
                    fontWeight: FontWeight.bold
                  ),
                ),
                
                30.height,

                // --- ILUSTRASI ---
                // Ganti Icon ini dengan Image.asset('assets/gambar_anda.png') 
                // jika Anda sudah menyimpan gambarnya.
                Container(
                  height: 250,
                  width: 250,
                  decoration: BoxDecoration(
                    // Placeholder visual agar mirip gambar
                    color: Colors.transparent,
                  ),
                  child: Image.asset(LSPassword, fit: BoxFit.contain),
                ),

                30.height,

                // Label "Masukkan Email Kamu" (Rata Kiri)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Masukkan Email Kamu", 
                    style: boldTextStyle(size: 14, color: Colors.black87)
                  ),
                ),
                
                10.height,

                // Input Email
                AppTextField(
                  controller: emailCont,
                  textFieldType: TextFieldType.EMAIL,
                  decoration: _buildInputDecoration('Email', errorText: emailError),
                  cursorColor: navyColor,
                  onChanged: (val) {
                    if (emailError != null) setState(() => emailError = null);
                  },
                ),

                30.height,

                // Tombol "Masuk" (Kirim Link)
                AppButton(
                  text: isLoading ? "Memproses..." : "Masuk", // Teks sesuai gambar
                  color: navyColor,
                  textColor: Colors.white,
                  width: context.width(),
                  shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  onTap: isLoading ? null : resetPassword,
                  elevation: 0,
                ),

                20.height,
                
                // Tombol Kembali (Opsional)
                Text("Kembali ke Login", style: secondaryTextStyle()).onTap((){
                  finish(context);
                }),
              ],
            ),
          ),

          // --- 3. Tombol Back di Pojok Kiri Atas (Opsional) ---
          Positioned(
            top: 50, left: 20,
            child: Icon(Icons.arrow_back, color: navyColor).onTap((){
              finish(context);
            }),
          ),
        ],
      ),
    );
  }
}