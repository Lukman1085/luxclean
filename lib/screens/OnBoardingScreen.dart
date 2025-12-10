import 'package:flutter/material.dart';
import 'package:laundry_service_app/fragments/HistoryFragment.dart';
import 'package:laundry_service_app/fragments/HomeFragment.dart';
import 'package:laundry_service_app/fragments/NotificationsFragment.dart';
import 'package:laundry_service_app/fragments/ProfileFragment.dart';
import 'package:laundry_service_app/fragments/OrderFragment.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OnBoardingScreen extends StatefulWidget {
  static String tag = '/OnBoardingScreen';

  final bool showSuccessDialog;
  final int initialIndex;

  OnBoardingScreen({this.showSuccessDialog = false, this.initialIndex = 0});

  @override
  OnBoardingScreenState createState() => OnBoardingScreenState();
}

class OnBoardingScreenState extends State<OnBoardingScreen> {
  void changeTab(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  int selectedIndex = 0;
  List<Widget> viewContainer = [];

  LSHomeFragment homeFragment = LSHomeFragment();
  HistoryFragment historyFragment = HistoryFragment();
  OrderFragment orderFragment = OrderFragment();
  NotificationsFragment notificationFragment = NotificationsFragment();
  LSProfileFragment profileFragment = LSProfileFragment();

  @override
  void initState() {
    super.initState();
    init();
    selectedIndex = widget.initialIndex;

    if (widget.showSuccessDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text("Pesanan Diterima!"),
            content: Text("Cek status pesanan Anda di Riwayat."),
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

  void _onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    Color navBackgroundColor = Color(0xFF091F5B);

    return Scaffold(
      body: viewContainer[selectedIndex],

      // FAB
      floatingActionButton: Container(
        height: 65,
        width: 65,
        child: FloatingActionButton(
          shape: CircleBorder(), // Bulat Sempurna
          backgroundColor: Colors.white,
          elevation: 5,
          onPressed: () {
            _onItemTapped(2);
          },
          child: Icon(Icons.add, size: 35, color: navBackgroundColor),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: BottomAppBar(
        // PERUBAHAN 1: Ganti CircularNotchedRectangle dengan Custom Shape
        shape: CircularNotchedRectangle(),
        notchMargin: 10.0, // Jarak lengkungan
        color: navBackgroundColor,
        elevation: 10,
        child: Container(
          height: 70,
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              // KIRI
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // PERUBAHAN 2: Masukkan Icon Outline & Filled
                  _buildNavItem(
                      iconActive: Icons.home_rounded,
                      iconInactive: Icons.home_outlined,
                      index: 0),
                  SizedBox(width: 30),
                  _buildNavItem(
                      iconActive: Icons.receipt_long_rounded,
                      iconInactive: Icons.receipt_long_outlined,
                      index: 1),
                ],
              ),

              // KANAN
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNotificationItem(3),
                  SizedBox(width: 30),
                  _buildNavItem(
                      iconActive: Icons.person_rounded,
                      iconInactive: Icons.person_outline_rounded,
                      index: 4),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET HELPER: ICON BIASA ---
  // Sekarang menerima 2 icon: Active & Inactive
  Widget _buildNavItem(
      {required IconData iconActive,
      required IconData iconInactive,
      required int index}) {
    bool isActive = selectedIndex == index;

    return InkWell(
      onTap: () => _onItemTapped(index),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: isActive
                  ? BoxDecoration(boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.6),
                        blurRadius: 15,
                        spreadRadius: 1,
                      )
                    ])
                  : null,
              child: Icon(
                // LOGIKA GANTI ICON
                isActive ? iconActive : iconInactive,
                color: Colors.white,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPER: NOTIFIKASI ---
  Widget _buildNotificationItem(int index) {
    bool isActive = selectedIndex == index;

    return InkWell(
      onTap: () => _onItemTapped(index),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: EdgeInsets.all(10),
        child: StreamBuilder<QuerySnapshot>(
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

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: isActive
                      ? BoxDecoration(boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.6),
                            blurRadius: 15,
                            spreadRadius: 1,
                          )
                        ])
                      : null,
                  child: Icon(
                    // LOGIKA GANTI ICON NOTIFIKASI
                    isActive
                        ? Icons.notifications
                        : Icons.notifications_none_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                if (unreadCount > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          color: Colors.red, shape: BoxShape.circle),
                      child: Text(
                        unreadCount > 9 ? "9+" : "$unreadCount",
                        style: TextStyle(
                            fontSize: 8,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
              ],
            );
          },
        ),
      ),
    );
  }
}
