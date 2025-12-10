import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:laundry_service_app/fragments/HistoryFragment.dart';
import 'package:laundry_service_app/fragments/HomeFragment.dart';
import 'package:laundry_service_app/fragments/NotificationsFragment.dart';
import 'package:laundry_service_app/fragments/ProfileFragment.dart';
import 'package:laundry_service_app/fragments/OrderFragment.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:laundry_service_app/utils/LSImages.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OnBoardingScreen extends StatefulWidget {
  static String tag = '/OnBoardingScreen';

  final bool showSuccessDialog;
  final int initialIndex; // 1. Tambahkan variabel ini

  // 2. Default index 0 (Home), tapi bisa diubah jadi 1 (History)
  OnBoardingScreen({this.showSuccessDialog = false, this.initialIndex = 0});

  @override
  OnBoardingScreenState createState() => OnBoardingScreenState();
}

class OnBoardingScreenState extends State<OnBoardingScreen> {
  int selectedIndex = 0;

  List<Widget> viewContainer = [];

  LSHomeFragment homeFragment = LSHomeFragment();
  HistoryFragment historyFragment = HistoryFragment();
  NotificationsFragment notificationFragment = NotificationsFragment();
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
      notificationFragment,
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
              label: 'Riwayat',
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
              label: 'Pesan',
            ),
            BottomNavigationBarItem(
              // HAPUS activeIcon, kita atur semuanya di sini
              icon: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('notifications')
                    .where('userId',
                        isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                    .where('isRead', isEqualTo: false)
                    .snapshots(),
                builder: (context, snapshot) {
                  int unreadCount = 0;
                  if (snapshot.hasData) {
                    unreadCount = snapshot.data!.docs.length;
                  }

                  // Tentukan Status Aktif (Index 3)
                  bool isActive = selectedIndex == 3;

                  return Stack(
                    clipBehavior: Clip.none, // Agar badge tidak terpotong
                    children: [
                      // ICON UTAMA (Berubah Warna & Bentuk sesuai status aktif)
                      Icon(
                        isActive ? Icons.notifications : Icons.notifications_none,
                        size: 24,
                        color: isActive ? LSColorPrimary : lightGrey, // <--- LOGIKA YANG BENAR
                      ),

                      // TITIK MERAH (BADGE)
                      if (unreadCount > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Text(unreadCount > 9 ? "9+" : "$unreadCount",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 7,
                                    fontWeight: FontWeight.bold)),
                          ),
                        )
                    ],
                  );
                },
              ),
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
              label: 'Profil',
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
