import 'package:flutter/material.dart';
import 'package:laundry_service_app/main.dart';
import 'package:laundry_service_app/screens/LSForgotPasswordScreen.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:laundry_service_app/utils/LSImages.dart';
import 'package:laundry_service_app/utils/LSWidgets.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/screens/SignUpScreen.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:nb_utils/nb_utils.dart';
//import 'package:laundry_service_app/screens/LSSignUpScreen.dart'; // Nanti kita buat

class SignInScreen extends StatefulWidget {
  static String tag = '/SignInScreen';

  @override
  SignInScreenState createState() => SignInScreenState();
}

class SignInScreenState extends State<SignInScreen> {
  // Controller untuk mengambil teks input
  final TextEditingController emailCont = TextEditingController();
  final TextEditingController passCont = TextEditingController();

  bool isLoading = false;

  // FUNGSI LOGIN FIREBASE
  void signIn() async {
    if (emailCont.text.isEmpty || passCont.text.isEmpty) {
      toast("Email dan Password harus diisi");
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailCont.text.trim(),
        password: passCont.text.trim(),
      );

      toast("Login Berhasil!");
      // Pindah ke Halaman Utama & Hapus riwayat halaman login
      OnBoardingScreen().launch(context, isNewTask: true);
    } on FirebaseAuthException catch (e) {
      String message = "Login Gagal";
      if (e.code == 'user-not-found')
        message = "Email tidak terdaftar";
      else if (e.code == 'wrong-password')
        message = "Password salah";
      else
        message = e.message ?? "Terjadi kesalahan";

      toast(message);
    } catch (e) {
      toast("Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: appBarWidget('Sign In', center: true, color: context.cardColor),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Selamat Datang Kembali!', style: boldTextStyle(size: 24)),
            8.height,
            Text('Silakan login untuk melanjutkan',
                style: secondaryTextStyle()),
            30.height,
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
              text: isLoading ? "Loading..." : "Sign In",
              color: LSColorPrimary,
              textColor: white,
              width: context.width(),
              onTap: isLoading
                  ? null
                  : () {
                      signIn();
                    },
            ),
            16.height,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Belum punya akun? ', style: secondaryTextStyle()),
                Text('Daftar di sini',
                        style: boldTextStyle(color: LSColorPrimary))
                    .onTap(() {
                  SignUpScreen().launch(context);
                }),
              ],
            )
          ],
        ),
      ),
    );
  }
}
