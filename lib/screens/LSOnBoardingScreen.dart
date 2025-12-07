import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:laundry_service_app/fragments/HistoryFragment.dart';
import 'package:laundry_service_app/fragments/LSHomeFragment.dart';
import 'package:laundry_service_app/fragments/LSNearByFragment.dart';
import 'package:laundry_service_app/fragments/NotificationsFragment.dart';
import 'package:laundry_service_app/fragments/ProfileFragment.dart';
import 'package:laundry_service_app/fragments/OrderFragment.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:laundry_service_app/utils/LSImages.dart';
import 'package:nb_utils/nb_utils.dart';

class LSOnBoardingScreen extends StatefulWidget {
  static String tag = '/LSOnBoardingScreen';

  final bool showSuccessDialog;
  final int initialIndex; // 1. Tambahkan variabel ini

  // 2. Default index 0 (Home), tapi bisa diubah jadi 1 (History)
  LSOnBoardingScreen({
    this.showSuccessDialog = false, 
    this.initialIndex = 0 
  });

  @override
  LSOnBoardingScreenState createState() => LSOnBoardingScreenState();
}

class LSOnBoardingScreenState extends State<LSOnBoardingScreen> {
  int selectedIndex = 0;

  List<Widget> viewContainer = [];

  LSHomeFragment homeFragment = LSHomeFragment();
  LSNearByFragment nearByFragment = LSNearByFragment();
  HistoryFragment historyFragment = HistoryFragment();
  NotificationsFragment notificationsFragment = NotificationsFragment();
  LSProfileFragment profileFragment = LSProfileFragment();
  OrderFragment orderFragment = OrderFragment();

  @override
  void initState() {
    super.initState();
    init();

    // 3. SET INDEX AWAL DARI PARAMETER
    selectedIndex = widget.initialIndex; 

    // 4. LOGIKA DIALOG (Tetap sama)
    if (widget.showSuccessDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text("Pesanan Diterima!"),
            content: Text("Cek status pesanan Anda di sini."),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text("OK"))
            ],
          ),
        );
      });
    }
  }

  init() async {
    viewContainer = [
      homeFragment,
      historyFragment,
      orderFragment,
      notificationsFragment,
      profileFragment,
    ];
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      body: viewContainer[selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
                color: context.scaffoldBackgroundColor,
                offset: Offset.fromDirection(3, 1),
                spreadRadius: 1,
                blurRadius: 5),
          ],
        ),
        child: BottomNavigationBar(
          items: [
            BottomNavigationBarItem(
              icon: SvgPicture.asset(LSHome,
                  fit: BoxFit.fitHeight,
                  color: lightGrey,
                  height: 24,
                  width: 24),
              activeIcon: SvgPicture.asset(LSHome,
                  color: LSColorPrimary, height: 24, width: 24),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(LSPin,
                  fit: BoxFit.fitHeight,
                  color: lightGrey,
                  height: 24,
                  width: 24),
              activeIcon: SvgPicture.asset(LSPin,
                  color: LSColorPrimary, height: 24, width: 24),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                Icons.add,
                color: lightGrey,
                size: 24,
              ),
              activeIcon: Icon(
                Icons.add,
                color: LSColorPrimary,
                size: 24,
              ),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(LSSale,
                  fit: BoxFit.fitHeight,
                  color: lightGrey,
                  height: 24,
                  width: 24),
              activeIcon: SvgPicture.asset(LSSale,
                  color: LSColorPrimary, height: 24, width: 24),
              label: 'Notifikasi',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(LSUser,
                  fit: BoxFit.fitHeight,
                  color: lightGrey,
                  height: 24,
                  width: 24),
              activeIcon: SvgPicture.asset(LSUser,
                  color: LSColorPrimary, height: 24, width: 24),
              label: 'Profile',
            ),
          ],
          currentIndex: selectedIndex,
          unselectedIconTheme: IconThemeData(color: lightGrey, size: 24),
          selectedIconTheme: IconThemeData(color: LSColorPrimary, size: 24),
          selectedLabelStyle: TextStyle(color: LSColorPrimary),
          onTap: (int index) {
            setState(() {
              selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
        ),
      ),
    );
  }
}
