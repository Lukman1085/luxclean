import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/main.dart';
import 'package:laundry_service_app/model/LSWalkThroughModel.dart';

// UBAH IMPORT INI SESUAI FILE LOGIN YANG KITA BUAT TADI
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
                      commonCacheImageWidget(
                        data.backgroundImg.validate(),
                        context.height() * 0.82,
                        width: context.width(),
                        fit: BoxFit.cover,
                      ),
                      Container(
                        color: appStore.isDarkModeOn
                            ? Colors.transparent
                            : white.withOpacity(0.5),
                        height: context.height(),
                        width: context.width(),
                      ),
                      Positioned(
                        top: context.height() * 0.14,
                        right: 0,
                        left: 0,
                        child: Column(
                          children: [
                            commonCacheImageWidget(data.img.validate(), 120,
                                fit: BoxFit.cover),
                            20.height,
                            Text(data.title.validate(),
                                style: boldTextStyle(size: 24)),
                            16.height,
                            Text(lsWalkSubTitle,
                                    style: secondaryTextStyle(),
                                    textAlign: TextAlign.center)
                                .paddingOnly(left: 8, right: 8),
                          ],
                        ).paddingOnly(left: 8, right: 8),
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
            width: currentIndex == 4 ? 90 : 50,
            color: LSColorPrimary,
            child: currentIndex == 4
                ? Text('Start'.toUpperCase(),
                        style: boldTextStyle(color: white))
                    .center()
                : Icon(Icons.arrow_right_alt_rounded, color: white),
          ).cornerRadiusWithClipRRect(25).onTap(
            () {
              if (currentIndex == 4) {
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