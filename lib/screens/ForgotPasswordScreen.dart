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
  
  // Variable Error & Sukses
  String? emailError;
  String? successMessage; // Variable baru untuk pesan sukses

  // --- WARNA TEMA ---
  final Color creamBgColor = Color(0xFFF8F5F0);
  final Color navyColor = Color(0xFF0C1D50);
  final Color lightBlueCircle = Color(0xFFDCE6F5);

  // Fungsi Reset Password Firebase
  void resetPassword() async {
    // 1. Reset status sebelum mulai
    setState(() {
      emailError = null;
      successMessage = null;
    });

    if (emailCont.text.isEmpty) {
      setState(() => emailError = "Email wajib diisi");
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: emailCont.text.trim(),
      );

      // 2. SUKSES: Tampilkan pesan hijau di layar (BUKAN TOAST)
      setState(() {
        successMessage = "Link reset password berhasil dikirim!\nSilakan cek email Anda.";
      });

      // Kita TIDAK memanggil finish(context) agar user sempat membaca pesannya.

    } on FirebaseAuthException catch (e) {
      // 3. ERROR: Tampilkan merah di bawah kolom
      if (e.code == 'user-not-found') {
        setState(() => emailError = "Email tidak terdaftar");
      } else if (e.code == 'invalid-email') {
        setState(() => emailError = "Format email salah");
      } else {
        // Error umum lain (misal koneksi)
        setState(() {
          successMessage = null; // Pastikan sukses hilang
          emailError = "Gagal: ${e.message}"; // Tampilkan sebagai error di bawah kolom
        });
      }
    } catch (e) {
      setState(() => emailError = "Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  // Input Decoration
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

                // Gambar Ilustrasi
                Container(
                  height: 250,
                  width: 250,
                  decoration: BoxDecoration(color: Colors.transparent),
                  child: Image.asset(LSPassword, fit: BoxFit.contain),
                ),

                30.height,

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
                    // Hilangkan error saat mengetik
                    if (emailError != null) setState(() => emailError = null);
                    // Hilangkan pesan sukses jika user mengetik ulang (mau kirim lagi)
                    if (successMessage != null) setState(() => successMessage = null);
                  },
                ),

                20.height,

                // --- BAGIAN PESAN SUKSES (HIJAU) ---
                // Hanya muncul jika successMessage ada isinya
                if (successMessage != null)
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1), // Background hijau tipis
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        8.width,
                        Expanded(
                          child: Text(
                            successMessage!,
                            style: TextStyle(color: Colors.green[800], fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                // ------------------------------------

                30.height,

                // Tombol Masuk
                AppButton(
                  text: isLoading ? "Memproses..." : "Masuk",
                  color: navyColor,
                  textColor: Colors.white,
                  width: context.width(),
                  shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  onTap: isLoading ? null : resetPassword,
                  elevation: 0,
                ),

                20.height,
                
                Text("Kembali ke Login", style: secondaryTextStyle()).onTap((){
                  finish(context);
                }),
              ],
            ),
          ),

          // Tombol Back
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