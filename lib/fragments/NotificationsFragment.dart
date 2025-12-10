import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:intl/intl.dart';
import 'package:laundry_service_app/screens/OrderDetailScreen.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';
import 'package:laundry_service_app/utils/LSColors.dart';

// Ganti nama class menjadi Fragment
class NotificationsFragment extends StatefulWidget {
  static String tag = '/NotificationFragment';

  @override
  NotificationsFragmentState createState() => NotificationsFragmentState();
}

class NotificationsFragmentState extends State<NotificationsFragment> {
  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    // Set warna status bar agar selaras dengan fragment lain
    setStatusBarColor(context.cardColor);
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: AppBar(
            title: Text("Notifikasi",
                style: boldTextStyle(size: 18, color: LSColorPrimary)), 
            centerTitle: true,
            
            backgroundColor: Colors.transparent, 
            elevation: 0,
            automaticallyImplyLeading: false, 

            leadingWidth: 80, 

            leading: Padding(
              padding: const EdgeInsets.only(top: 8.0, bottom: 8.0), 
              child: Container(
                decoration: BoxDecoration(
                  color: LSColorPrimary,
                  shape: BoxShape.circle,
                  boxShadow: defaultBoxShadow(blurRadius: 5),
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.arrow_back, color: white, size: 20),
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      finish(context);
                    } else {
                      final mainScreenState = context.findAncestorStateOfType<OnBoardingScreenState>();
                      mainScreenState?.changeTab(0);
                    }
                  },
                ),
              ),
            ),
          ),
      body: user == null
          ? Center(child: Text("Silakan login untuk melihat notifikasi"))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('notifications')
                  .where('userId', isEqualTo: user.uid)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                // 1. Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                // 2. Data Kosong
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_off_outlined,
                            size: 80, color: Colors.grey[300]),
                        16.height,
                        Text("Belum ada notifikasi",
                            style: secondaryTextStyle(size: 16)),
                      ],
                    ),
                  );
                }

                // 3. Ada Data
                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var doc = snapshot.data!.docs[index];
                    Map<String, dynamic> data =
                        doc.data() as Map<String, dynamic>;

                    bool isRead = data['isRead'] ?? false;

                    // Format Waktu
                    String time = "-";
                    if (data['createdAt'] != null) {
                      DateTime dt = DateTime.parse(data['createdAt']);
                      time = DateFormat('dd MMM HH:mm').format(dt);
                    }

                    return Container(
                      margin: EdgeInsets.only(bottom: 12),
                      decoration: boxDecorationRoundedWithShadow(
                        12,
                        backgroundColor: isRead
                            ? context.cardColor // Putih/Gelap (Sudah baca)
                            : Colors.blue
                                .withOpacity(0.05), // Agak biru (Belum baca)
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.all(12),
                        leading: Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isRead
                                ? Colors.grey[200]
                                : Colors.blue.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.notifications,
                            color: isRead ? Colors.grey : Colors.blue,
                            size: 20,
                          ),
                        ),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(data['title'] ?? "-",
                                    style: boldTextStyle(size: 14))
                                .expand(),
                            if (!isRead)
                              Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle))
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            6.height,
                            Text(data['body'] ?? "-",
                                style: primaryTextStyle(size: 13)),
                            8.height,
                            Text(time, style: secondaryTextStyle(size: 11)),
                          ],
                        ),
                        onTap: () async {
                          // 1. Tandai sudah dibaca di Firebase (Logika Lama)
                          if (!isRead) {
                            await FirebaseFirestore.instance
                                .collection('notifications')
                                .doc(doc.id)
                                .update({'isRead': true});
                          }

                          // 2. LOGIKA BARU: Navigasi ke Detail Order
                          // Ambil orderId dari data firebase
                          String? orderId = data['orderId'];

                          // Cek apakah orderId ada isinya?
                          if (orderId != null && orderId.isNotEmpty) {
                            // Navigasi ke halaman OrderDetailScreen
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    OrderDetailScreen(orderId: orderId),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
