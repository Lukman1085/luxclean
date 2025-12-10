import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:laundry_service_app/fragments/NotificationsFragment.dart';
import 'package:laundry_service_app/screens/OrderDetailScreen.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/model/ListBahan.dart';
import 'package:laundry_service_app/screens/CategoryDetailScreen.dart';
import 'package:laundry_service_app/components/CategoryItemComponent.dart';
import 'package:laundry_service_app/screens/AllCategoriesScreen.dart';

class LSHomeFragment extends StatefulWidget {
  static String tag = '/LSHomeFragment';

  @override
  LSHomeFragmentState createState() => LSHomeFragmentState();
}

class LSHomeFragmentState extends State<LSHomeFragment> {
  User? currentUser = FirebaseAuth.instance.currentUser;
  String displayName = "Tamu";
  String location = "Memuat lokasi...";

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    if (currentUser != null) {
      displayName = currentUser!.displayName ?? "User";

      FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid)
          .get()
          .then((doc) {
        if (doc.exists && mounted) {
          setState(() {
            location = doc['alamat'] ?? "Lokasi belum diatur";
            if (location.length > 30)
              location = location.substring(0, 30) + "...";
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      body: NestedScrollView(
        // ... (Header SliverAppBar TETAP SAMA) ...
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SliverAppBar(
              expandedHeight: 220, 
              floating: false,
              pinned: true,
              automaticallyImplyLeading: false,
              backgroundColor: LSColorPrimary,
              elevation: innerBoxIsScrolled ? 4 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              title: Row(
                children: [
                  // Ganti CircleAvatar di title SliverAppBar dengan ini:
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white24,
                    // Mengambil foto dari Firebase Auth
                    backgroundImage: currentUser?.photoURL != null 
                        ? NetworkImage(currentUser!.photoURL!) 
                        : null,
                    // Jika foto null, tampilkan ikon default
                    child: currentUser?.photoURL == null 
                        ? Icon(Icons.person, color: white, size: 20) 
                        : null,
                  ),
                  10.width,
                  Text("Halo, $displayName",
                      style: boldTextStyle(color: white, size: 16)),
                ],
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF0C36A7), 
                        Color(0xFF091F5B), 
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start, 
                      children: [
                        100.height, 
                        
                        // LOKASI (Sekarang jaraknya bisa kamu atur manual lewat angka di atas)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.location_on, color: Colors.white, size: 14),
                              4.width,
                              Text(location,
                                  style: primaryTextStyle(
                                      color: Colors.white, size: 12)),
                            ],
                          ),
                        ),
                        14.height,
                        Text("Ahli Perawatan Bahan Khusus",
                            style: boldTextStyle(color: Colors.white, size: 20)),
                        Text("Kulit, Sutra, Wol, & Sepatu Premium",
                            style: secondaryTextStyle(
                                color: Colors.white70, size: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            )
          ];
        },

        body: SingleChildScrollView(
          padding: EdgeInsets.only(top: 24, bottom: 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildActiveOrderCard(),

              // --- KATEGORI ---
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Kategori Bahan", style: boldTextStyle(size: 18)),
                    TextButton(
                      onPressed: () {
                        AllCategoriesScreen().launch(context);
                      },
                      child: Text("Lihat Semua",
                          style: secondaryTextStyle(
                              size: 12, color: LSColorPrimary)),
                    )
                  ],
                ),
              ),
              16.height,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Wrap(
                  alignment: WrapAlignment.start,
                  runSpacing: 16,
                  spacing: 16,
                  children: dataLaundry.take(4).map((kategori) {
                    return CategoryItemComponent(category: kategori);
                  }).toList(),
                ),
              ),

              30.height,

              // ============================================
              // TAMBAHAN 1: CARA KERJA (HOW IT WORKS)
              // ============================================
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text("Cara Kerja Kami", style: boldTextStyle(size: 18)),
              ),
              16.height,
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                padding: EdgeInsets.all(20),
                decoration: boxDecorationRoundedWithShadow(12,
                    backgroundColor: Colors.white),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStepItem("1", "Pesan", Icons.touch_app),
                    _buildArrow(),
                    _buildStepItem("2", "Jemput", Icons.directions_bike),
                    _buildArrow(),
                    _buildStepItem("3", "Proses", Icons.local_laundry_service),
                    _buildArrow(),
                    _buildStepItem("4", "Antar", Icons.home),
                  ],
                ),
              ),

              30.height,

              // ============================================
              // TAMBAHAN 2: KENAPA KAMI (ABOUT US)
              // ============================================
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text("Kenapa Memilih Kami?",
                    style: boldTextStyle(size: 18)),
              ),
              16.height,
              // Menggunakan ListView horizontal untuk fitur unggulan
              Container(
                height: 160,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildFeatureCard(
                        icon: Icons.verified_user,
                        color: Colors.blue,
                        title: "Spesialis Kulit",
                        desc:
                            "Conditioning khusus untuk mencegah jaket kulit retak." // [cite: 2, 49]
                        ),
                    _buildFeatureCard(
                        icon: Icons.water_drop,
                        color: Colors.teal,
                        title: "Wet Cleaning",
                        desc:
                            "Metode basah yang aman untuk Denim & Parasut." // [cite: 3, 5]
                        ),
                    _buildFeatureCard(
                        icon: Icons.dry_cleaning,
                        color: Colors.purple,
                        title: "Premium Dry Clean",
                        desc:
                            "Menjaga tekstur Sutra & Wol tetap sempurna." // [cite: 6, 29]
                        ),
                  ],
                ),
              ),

              30.height,

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text("Promo Eksklusif", style: boldTextStyle(size: 18)),
              ),
              16.height,
              Container(
                height: 140,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildPromoCard(Color(0xFF2C3E50), "Leather Care",
                        "Diskon 20% SPA Sepatu & Tas"),
                    _buildPromoCard(Color(0xFFC0392B), "Premium Wash",
                        "Gratis Pickup untuk Gaun"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET HELPER BARU ---

  // 1. Item Langkah (Cara Kerja)
  Widget _buildStepItem(String number, String label, IconData icon) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: LSColorPrimary.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: LSColorPrimary, size: 24),
        ),
        8.height,
        Text(label, style: boldTextStyle(size: 12)),
      ],
    );
  }

  // 2. Panah Penghubung
  Widget _buildArrow() {
    return Icon(Icons.arrow_right_alt, color: Colors.grey[300]);
  }

  // 3. Kartu Fitur (About Us)
  Widget _buildFeatureCard(
      {required IconData icon,
      required Color color,
      required String title,
      required String desc}) {
    return Container(
      width: 150, // Lebar kartu
      margin: EdgeInsets.only(right: 16),
      padding: EdgeInsets.all(16),
      decoration:
          boxDecorationRoundedWithShadow(12, backgroundColor: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 24),
          ),
          12.height,
          Text(title, style: boldTextStyle(size: 14)),
          4.height,
          Text(desc,
              style: secondaryTextStyle(size: 10),
              maxLines: 3,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  // ... (Sisa Widget Helper lama: _buildNotificationBadge, _buildActiveOrderCard, _buildPromoCard TETAP SAMA) ...
  Widget _buildNotificationBadge(BuildContext context) {
    if (currentUser == null)
      return IconButton(icon: Icon(Icons.notifications), onPressed: null);

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('notifications')
          .where('userId', isEqualTo: currentUser!.uid)
          .where('isRead', isEqualTo: false)
          .snapshots(),
      builder: (context, snapshot) {
        int count = 0;
        if (snapshot.hasData) count = snapshot.data!.docs.length;

        return Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: Icon(Icons.notifications_outlined, color: white),
              onPressed: () {
                NotificationsFragment().launch(context);
              },
            ),
            if (count > 0)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration:
                      BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: Text(
                    count > 9 ? "9+" : "$count",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              )
          ],
        ).paddingRight(8);
      },
    );
  }

  Widget _buildActiveOrderCard() {
    if (currentUser == null) return SizedBox();
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .where('user_id', isEqualTo: currentUser!.uid)
          .orderBy('tgl_pesanan', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return SizedBox();
        var activeDocs = snapshot.data!.docs
            .where((doc) => doc['status'] != 'Selesai')
            .toList();
        if (activeDocs.isEmpty) return SizedBox();

        var data = activeDocs.first.data() as Map<String, dynamic>;
        return Container(
          margin: EdgeInsets.fromLTRB(16, 0, 16, 24),
          padding: EdgeInsets.all(16),
          decoration:
              boxDecorationRoundedWithShadow(12, backgroundColor: Colors.white),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Status Pesanan Terkini",
                      style: boldTextStyle(size: 14)),
                  Text(data['status'] ?? "Proses",
                      style: boldTextStyle(color: LSColorPrimary, size: 12)),
                ],
              ),
              Divider(),
              Row(
                children: [
                  Icon(Icons.local_laundry_service, color: Colors.grey),
                  10.width,
                  Text("Estimasi: 2-3 Hari Kerja", style: secondaryTextStyle())
                      .expand(),
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: LSColorPrimary,
                          minimumSize: Size(0, 30)),
                      onPressed: () {
                        OrderDetailScreen(orderId: activeDocs.first.id)
                            .launch(context);
                      },
                      child: Text("Lacak",
                          style: TextStyle(fontSize: 12, color: white)))
                ],
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildPromoCard(Color color, String title, String subtitle) {
    return Container(
      width: 260,
      margin: EdgeInsets.only(right: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 10,
                offset: Offset(0, 5))
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.verified, color: Colors.white54, size: 30),
          Spacer(),
          Text(title, style: boldTextStyle(color: white, size: 20)),
          4.height,
          Text(subtitle,
              style: primaryTextStyle(color: white.withOpacity(0.9), size: 14)),
        ],
      ),
    );
  }
}
