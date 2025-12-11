import 'package:flutter/material.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/screens/SignUpScreen.dart';
import 'package:laundry_service_app/screens/ForgotPasswordScreen.dart';

import 'package:firebase_auth/firebase_auth.dart';

class SignInScreen extends StatefulWidget {
  static String tag = '/SignInScreen';

  @override
  SignInScreenState createState() => SignInScreenState();
}

class SignInScreenState extends State<SignInScreen> {
  // Controller
  final TextEditingController emailCont = TextEditingController();
  final TextEditingController passCont = TextEditingController();

  bool isLoading = false;

  // --- VARIABLE ERROR ---
  String? emailError;
  String? passError;

  // --- WARNA TEMA ---
  final Color creamBgColor = Color(0xFFF8F5F0);
  final Color navyColor = Color(0xFF0C1D50);
  final Color lightBlueCircle = Color(0xFFDCE6F5);

  void signIn() async {
    // 1. Reset semua pesan error merah sebelum proses dimulai
    setState(() {
      emailError = null;
      passError = null;
    });

    bool isValid = true;

    // --- VALIDASI LOKAL (Cek Kosong) ---
    // Jika user membiarkan kosong, kita anggap "Dua-duanya salah" atau salah satu salah
    if (emailCont.text.isEmpty) {
      setState(() => emailError = "Email wajib diisi");
      isValid = false;
    }
    if (passCont.text.isEmpty) {
      setState(() => passError = "Password wajib diisi");
      isValid = false;
    }

    if (!isValid) return; // Stop jika ada yang kosong

    setState(() => isLoading = true);

    try {
      // 2. Proses Login ke Firebase
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailCont.text.trim(),
        password: passCont.text.trim(),
      );

      toast("Login Berhasil!");
      OnBoardingScreen().launch(context, isNewTask: true);

    } on FirebaseAuthException catch (e) {
      print("Login Error Code: ${e.code}"); // Cek kode di console

      // --- LOGIKA 3 KEMUNGKINAN ---

      if (e.code == 'user-not-found') {
        // KEMUNGKINAN 1: EMAIL SALAH (Tidak Terdaftar)
        // Alert hanya muncul di bawah Email
        setState(() {
          emailError = "Email belum terdaftar";
        });

      } else if (e.code == 'wrong-password') {
        // KEMUNGKINAN 2: PASSWORD SALAH
        // Alert hanya muncul di bawah Password
        setState(() {
          passError = "Password salah";
        });

      } else if (e.code == 'invalid-email') {
        // Format email aneh, alert di Email
        setState(() {
           emailError = "Format email salah";
        });

      } else {
        // KEMUNGKINAN 3: DUA-DUANYA SALAH / UMUM
        // (Biasanya code: 'invalid-credential' atau error lain)
        // Kita munculkan alert di KEDUA kolom agar user mengecek semuanya
        setState(() {
          emailError = "Email Salah";
          passError = "Password Salah";
        });
        
        // Opsional: Tampilkan toast jika errornya aneh (misal jaringan)
        if (e.code != 'invalid-credential') {
           toast("Gagal: ${e.message}");
        }
      }

    } catch (e) {
      toast("Error Sistem: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  // Helper Input Decoration
  InputDecoration _buildInputDecoration(String label, {String? errorText}) {
    return InputDecoration(
      contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      labelText: label,
      labelStyle: TextStyle(color: navyColor.withOpacity(0.7)),
      
      errorText: errorText, // Menampilkan error merah spesifik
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
          // --- Background Decoration ---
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

          // --- Content ---
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                80.height, // Spacer atas sedikit ditambah agar logo turun
                
                // Logo
                Text(
                  'Luxclean',
                  style: TextStyle(fontFamily: 'Pacifico', fontSize: 42, color: Color(0xFF6DA7D9), fontWeight: FontWeight.bold),
                ),
                
                60.height, // Jarak antara Logo dan Form

                // Input Email
                AppTextField(
                  controller: emailCont,
                  textFieldType: TextFieldType.EMAIL,
                  decoration: _buildInputDecoration('Email Address', errorText: emailError),
                  cursorColor: navyColor,
                  onChanged: (val) {
                    if (emailError != null) setState(() => emailError = null);
                  },
                ),
                16.height,

                // Input Password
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
                // Lupa Password
                Align(
                  alignment: Alignment.centerRight,
                  child: Text("Lupa Password?", style: secondaryTextStyle(size: 14)).onTap((){
                    ForgotPasswordScreen().launch(context);
                  }),
                ),

                30.height,

                // Tombol Sign In
                AppButton(
                  text: isLoading ? "Memproses..." : "Masuk",
                  color: navyColor,
                  textColor: Colors.white,
                  width: context.width(),
                  shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  onTap: isLoading ? null : signIn,
                  elevation: 0,
                ),

                30.height,
                Divider(color: Colors.grey[300], thickness: 1),
                30.height,

                // Footer ke Sign Up
                Text("Belum punya akun?", style: secondaryTextStyle(size: 16)),
                16.height,

                AppButton(
                  text: "Daftar",
                  color: navyColor,
                  textColor: Colors.white,
                  width: context.width(),
                  shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  onTap: () {
                    SignUpScreen().launch(context);
                  },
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