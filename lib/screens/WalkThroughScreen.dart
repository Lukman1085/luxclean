import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/main.dart';
import 'package:laundry_service_app/model/LSWalkThroughModel.dart';

import 'package:laundry_service_app/screens/SignInScreen.dart';

import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:laundry_service_app/utils/LSContstants.dart';
import 'package:laundry_service_app/utils/LSWidgets.dart';

class WalkThroughScreen extends StatefulWidget {
  static String tag = '/WalkThroughScreen';

  @override
  WalkThroughScreenState createState() => WalkThroughScreenState();
}

class WalkThroughScreenState extends State<WalkThroughScreen> {
  int currentIndex = 0;
  PageController pageController = PageController();

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    pageController.addListener(() {
      currentIndex = pageController.page.validate().toInt();
      setState(() {});
    });
    await 2.seconds.delay;
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  // Fungsi Navigasi ke Halaman Login
  void goToSignIn() {
    // Gunakan finish() agar user tidak bisa back ke walkthrough
    finish(context);
    SignInScreen().launch(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: context.height() * 0.89,
            child: PageView.builder(
                controller: pageController,
                itemCount: lsWalkThroughList.length,
                itemBuilder: (_, index) {
                  LSWalkThroughModel data = lsWalkThroughList[index];

                  return Stack(
                    children: [
                      Container(
                        color: appStore.isDarkModeOn
                            ? Colors.transparent
                            : white.withOpacity(0.5),
                        height: context.height(),
                        width: context.width(),
                      ),
                      Positioned(
                        top: context.height() * 0.2, // Sedikit lebih ke atas
                        right: 0,
                        left: 0,
                        child: Column(
                          children: [
                            // Gambar dibuat responsif (30% dari tinggi layar)
                            commonCacheImageWidget(
                              data.img.validate(),
                              context.height() * 0.3, 
                              fit: BoxFit.contain, // Contain menjaga rasio gambar asli
                            ),
                            40.height, // Beri jarak lebih luas antara gambar dan teks
                            
                            // Judul Rata Tengah & Padding
                            Text(
                              data.title.validate(),
                              style: boldTextStyle(size: 22),
                              textAlign: TextAlign.center, // Membuat teks rata tengah
                            ).paddingSymmetric(horizontal: 32), // Padding kiri-kanan lebih lebar
                            
                            16.height,
                            
                            // Subjudul Rata Tengah & Padding
                            Text(
                              data.subTitle.validate(),
                              style: secondaryTextStyle(),
                              textAlign: TextAlign.center, // Membuat teks rata tengah
                            ).paddingSymmetric(horizontal: 32),
                          ],
                        ),
                      )
                    ],
                  );
                }),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: DotIndicator(
                    pageController: pageController,
                    pages: lsWalkThroughList,
                    indicatorColor: LSColorPrimary)
                .center(),
          ),
        ],
      ),
      bottomNavigationBar: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () {
              // Panggil fungsi ke Login
              goToSignIn();
            },
            child: Text('SKIP', style: boldTextStyle(color: LSColorPrimary)),
          ),
          Container(
            height: 50,
            width: currentIndex == 5 ? 90 : 50,
            color: LSColorPrimary,
            child: currentIndex == 5
                ? Text('Start'.toUpperCase(),
                        style: boldTextStyle(color: white))
                    .center()
                : Icon(Icons.arrow_right_alt_rounded, color: white),
          ).cornerRadiusWithClipRRect(25).onTap(
            () {
              if (currentIndex == 5) {
                // Panggil fungsi ke Login jika sudah halaman terakhir
                goToSignIn();
              } else {
                pageController.nextPage(
                    duration: Duration(milliseconds: 500), curve: Curves.ease);
              }
              setState(() {});
            },
            borderRadius: BorderRadius.circular(25),
          ).paddingRight(12),
        ],
      ).paddingBottom(8),
    );
  }
}
