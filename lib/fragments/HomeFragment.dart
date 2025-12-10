import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:laundry_service_app/fragments/NotificationsFragment.dart'; // Pastikan path benar
import 'package:laundry_service_app/screens/OrderDetailScreen.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:nb_utils/nb_utils.dart';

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
      
      // Ambil lokasi dari Firestore
      FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).get().then((doc) {
        if (doc.exists && mounted) {
          setState(() {
            location = doc['alamat'] ?? "Lokasi belum diatur";
            if (location.length > 30) location = location.substring(0, 30) + "...";
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA), // Background bersih premium
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SliverAppBar(
              expandedHeight: 180, 
              floating: false,
              pinned: true, // Agar Nama tetap nempel di atas saat scroll
              automaticallyImplyLeading: false,
              backgroundColor: LSColorPrimary,
              elevation: innerBoxIsScrolled ? 4 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              
              // --- 1. TITLE (NAMA USER - TETAP MUNCUL SAAT SCROLL) ---
              title: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.person, color: white, size: 20),
                    radius: 18,
                  ),
                  10.width,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Halo, $displayName", style: boldTextStyle(color: white, size: 16)),
                    ],
                  ),
                ],
              ),
              
              // --- 2. ACTIONS (BADGE NOTIFIKASI) ---
              actions: [
                _buildNotificationBadge(context)
              ],

              // --- 3. BACKGROUND HEADER (LOKASI & TAGLINE) ---
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [LSColorPrimary, Color(0xFF3B64F4)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 90, 20, 20), // Padding agar tidak tertutup Title
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20)
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.location_on, color: Colors.white, size: 14),
                              4.width,
                              Text(location, style: primaryTextStyle(color: Colors.white, size: 12)),
                            ],
                          ),
                        ),
                        12.height,
                        Text(
                          "Ahli Perawatan Bahan Khusus", 
                          style: boldTextStyle(color: Colors.white, size: 20)
                        ),
                        Text(
                          "Kulit, Sutra, Wol, & Sepatu Premium", 
                          style: secondaryTextStyle(color: Colors.white70, size: 12)
                        ),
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
              
              // --- 4. ACTIVE ORDER CARD ---
              _buildActiveOrderCard(),

              // --- 5. GRID BAHAN & PENANGANAN (PENGGANTI LAYANAN) ---
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Spesialisasi Bahan", style: boldTextStyle(size: 18)),
                    Text("Info Detail", style: secondaryTextStyle(size: 12)),
                  ],
                ),
              ),
              16.height,
              
              // Grid Manual
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Wrap(
                  alignment: WrapAlignment.spaceEvenly,
                  runSpacing: 16,
                  spacing: 16,
                  children: [
                    _buildMaterialItem(Icons.accessibility_new, "Kulit", Colors.brown, 
                      "Perawatan Kulit (Leather)", 
                      "Menggunakan pembersih khusus (surface clean) lalu conditioning untuk mencegah retak[cite: 2]."),
                    
                    _buildMaterialItem(Icons.style, "Sutra", Colors.purple, 
                      "Perawatan Sutra (Silk)", 
                      "Pencucian menggunakan metode dry cleaning untuk menjaga kilau dan tekstur kain[cite: 6]."),
                    
                    _buildMaterialItem(Icons.all_inclusive, "Wol", Colors.grey, 
                      "Perawatan Wol", 
                      "Dry cleaning khusus untuk mencegah penyusutan dan menjaga bentuk serat[cite: 29]."),
                    
                    _buildMaterialItem(Icons.checkroom, "Gaun", Colors.pink, 
                      "Perawatan Gaun/Chiffon", 
                      "Metode dry cleaning untuk mempertahankan bentuk dan mencegah kusut parah[cite: 7]."),
                      
                    _buildMaterialItem(Icons.shopping_bag, "Denim", Colors.blue, 
                      "Perawatan Denim", 
                      "Wet cleaning dengan air dingin, dibalik saat dicuci untuk menjaga warna asli[cite: 3, 22]."),
                    
                    _buildMaterialItem(Icons.roller_skating, "Sepatu", Colors.teal, 
                      "Perawatan Sepatu", 
                      "Deep cleaning, unyellowing, hingga repaint untuk bahan kulit, kanvas, dan suede[cite: 46, 47]."),
                  ],
                ),
              ),

              30.height,

              // --- 6. PROMO BANNER (Tetap ada biar cantik) ---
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
                    _buildPromoCard(Color(0xFF2C3E50), "Leather Care", "Diskon 20% SPA Sepatu & Tas"),
                    _buildPromoCard(Color(0xFFC0392B), "Premium Wash", "Gratis Pickup untuk Gaun"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET HELPER: NOTIFIKASI BADGE ---
  Widget _buildNotificationBadge(BuildContext context) {
    if (currentUser == null) return IconButton(icon: Icon(Icons.notifications), onPressed: null);

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('notifications')
          .where('userId', isEqualTo: currentUser!.uid)
          .where('isRead', isEqualTo: false) // Hitung yang belum dibaca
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
                // Buka halaman notifikasi (Import filenya dulu di atas)
                NotificationsFragment().launch(context);
              },
            ),
            if (count > 0)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: Text(
                    count > 9 ? "9+" : "$count",
                    style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                  ),
                ),
              )
          ],
        ).paddingRight(8);
      },
    );
  }

  // --- WIDGET HELPER: MATERIAL ITEM (POPUP DESKRIPSI) ---
  Widget _buildMaterialItem(IconData icon, String label, Color color, String titleDesc, String bodyDesc) {
    return Container(
      width: (context.width() - 60) / 3, // 3 kolom
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: boxDecorationRoundedWithShadow(16, backgroundColor: Colors.white),
            child: Icon(icon, color: color, size: 30),
          ),
          8.height,
          Text(label, style: boldTextStyle(size: 12)),
        ],
      ).onTap(() {
        // TAMPILKAN POPUP DESKRIPSI
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Icon(icon, color: color, size: 24),
                10.width,
                Expanded(child: Text(titleDesc, style: boldTextStyle(size: 16))),
              ],
            ),
            content: Text(bodyDesc, style: primaryTextStyle(size: 14, height: 1.5)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text("Mengerti", style: boldTextStyle(color: LSColorPrimary)),
              )
            ],
          ),
        );
      }),
    );
  }

  // --- WIDGET HELPER: ORDER AKTIF (Sama seperti sebelumnya) ---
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
        var activeDocs = snapshot.data!.docs.where((doc) => doc['status'] != 'Selesai').toList();
        if (activeDocs.isEmpty) return SizedBox();

        var data = activeDocs.first.data() as Map<String, dynamic>;
        return Container(
          margin: EdgeInsets.fromLTRB(16, 0, 16, 24),
          padding: EdgeInsets.all(16),
          decoration: boxDecorationRoundedWithShadow(12, backgroundColor: Colors.white),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Status Pesanan Terkini", style: boldTextStyle(size: 14)),
                  Text(data['status'] ?? "Proses", style: boldTextStyle(color: LSColorPrimary, size: 12)),
                ],
              ),
              Divider(),
              Row(
                children: [
                  Icon(Icons.local_laundry_service, color: Colors.grey),
                  10.width,
                  Text("Estimasi: 2-3 Hari Kerja", style: secondaryTextStyle()).expand(),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: LSColorPrimary, minimumSize: Size(0, 30)),
                    onPressed: () {
                      OrderDetailScreen(orderId: activeDocs.first.id).launch(context);
                    }, 
                    child: Text("Lacak", style: TextStyle(fontSize: 12, color: white))
                  )
                ],
              )
            ],
          ),
        );
      },
    );
  }

  // --- WIDGET HELPER: PROMO ---
  Widget _buildPromoCard(Color color, String title, String subtitle) {
    return Container(
      width: 260,
      margin: EdgeInsets.only(right: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10, offset: Offset(0, 5))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.verified, color: Colors.white54, size: 30),
          Spacer(),
          Text(title, style: boldTextStyle(color: white, size: 20)),
          4.height,
          Text(subtitle, style: primaryTextStyle(color: white.withOpacity(0.9), size: 14)),
        ],
      ),
    );
  }
}