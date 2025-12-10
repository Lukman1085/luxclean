import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
// Import halaman tambah alamat yang baru dibuat
import 'package:laundry_service_app/screens/AddAddressScreen.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';

class SavedAddressesScreen extends StatefulWidget {
  @override
  _SavedAddressesScreenState createState() => _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  User? currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    setStatusBarColor(context.scaffoldBackgroundColor, statusBarIconBrightness: Brightness.dark);
  }

  // --- LOGIC 1: SET FAVORIT (PRIMARY) ---
  Future<void> _setAsPrimary(String docId) async {
    CollectionReference addrRef = FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser!.uid)
        .collection('addresses');

    // Batch write agar atomik (semua sukses atau semua gagal)
    WriteBatch batch = FirebaseFirestore.instance.batch();

    // 1. Ambil semua alamat user
    var allDocs = await addrRef.get();
    
    // 2. Set semua jadi false
    for (var doc in allDocs.docs) {
      batch.update(doc.reference, {'isPrimary': false});
    }

    // 3. Set yang dipilih jadi true
    batch.update(addrRef.doc(docId), {'isPrimary': true});

    await batch.commit();
    toast("Alamat utama diperbarui");
    finish(context); // Tutup BottomSheet
  }

  // --- LOGIC 2: HAPUS ALAMAT ---
  void _deleteAddress(String docId) {
    finish(context); // Tutup BottomSheet dulu
    showConfirmDialogCustom(
      context,
      title: "Hapus Alamat?",
      subTitle: "Alamat ini akan dihapus permanen dari daftar Anda.",
      dialogType: DialogType.DELETE,
      positiveText: "Hapus",
      negativeText: "Batal",
      primaryColor: Colors.red,
      onAccept: (c) async {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser!.uid)
            .collection('addresses')
            .doc(docId)
            .delete();
        toast("Alamat dihapus");
      },
    );
  }

  // --- LOGIC 3: TAMPILKAN OPSI (OVERLAY) ---
  void _showOptions(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    bool isPrimary = data['isPrimary'] ?? false;

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, color: Colors.grey[300]).cornerRadiusWithClipRRect(2),
              20.height,
              
              // Opsi 1: Jadikan Utama (Hanya jika belum utama)
              if (!isPrimary)
                ListTile(
                  leading: Icon(Icons.star, color: Colors.orange),
                  title: Text("Jadikan Alamat Utama", style: boldTextStyle()),
                  onTap: () => _setAsPrimary(doc.id),
                ),
              
              // Opsi 2: Edit
              ListTile(
                leading: Icon(Icons.edit, color: LSColorPrimary),
                title: Text("Ubah Alamat", style: boldTextStyle()),
                onTap: () {
                  finish(context); // Tutup sheet
                  // Buka halaman AddAddress dengan data lama
                  AddAddressScreen(docId: doc.id, initialData: data).launch(context);
                },
              ),

              Divider(),

              // Opsi 3: Hapus
              ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text("Hapus Alamat", style: boldTextStyle(color: Colors.red)),
                onTap: () => _deleteAddress(doc.id),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER ---
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: LSColorPrimary, 
                      shape: BoxShape.circle,
                      boxShadow: defaultBoxShadow(blurRadius: 5), 
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: Icon(Icons.arrow_back, color: white, size: 20), 
                      onPressed: () {
                        // Logika Navigasi Cerdas
                        if (Navigator.canPop(context)) {
                          finish(context);
                        } else {
                          final mainScreenState =
                              context.findAncestorStateOfType<OnBoardingScreenState>();
                          mainScreenState?.changeTab(0);
                        }
                      },
                    ),
                  ),
                  
                  16.width,
                  Text("Alamat Tersimpan", style: boldTextStyle(size: 18, color: LSColorPrimary)),
                  
                  Spacer(),
                  // Tombol Tambah
                  AppButton(
                    text: "Tambah",
                    color: LSColorPrimary,
                    textColor: white,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    height: 35,
                    shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    textStyle: boldTextStyle(color: white, size: 12),
                    onTap: () {
                      // Buka halaman tambah (tanpa data awal)
                      AddAddressScreen().launch(context);
                    },
                  )
                ],
              ),
            ),

            // --- STREAM BUILDER LIST ---
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(currentUser!.uid)
                    .collection('addresses')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.location_off, size: 80, color: Colors.grey[300]),
                          16.height,
                          Text("Belum ada alamat tersimpan", style: secondaryTextStyle()),
                        ],
                      ),
                    );
                  }

                  // LOGIC SORTING: Favorit (isPrimary == true) ditaruh paling atas
                  List<DocumentSnapshot> docs = snapshot.data!.docs;
                  docs.sort((a, b) {
                    bool aPrime = (a.data() as Map)['isPrimary'] ?? false;
                    bool bPrime = (b.data() as Map)['isPrimary'] ?? false;
                    if (aPrime && !bPrime) return -1; // a di atas
                    if (!aPrime && bPrime) return 1;  // b di atas
                    return 0;
                  });

                  return ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      var doc = docs[index];
                      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                      bool isPrimary = data['isPrimary'] ?? false;

                      return Container(
                        margin: EdgeInsets.only(bottom: 20),
                        decoration: boxDecorationRoundedWithShadow(
                          16,
                          backgroundColor: white,
                          shadowColor: Colors.grey.withOpacity(0.2),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // HEADER CARD (Biru/Dark)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: LSColorPrimary,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      // Ikon Bintang jika Favorit
                                      Icon(isPrimary ? Icons.star : Icons.location_on, 
                                           color: isPrimary ? Colors.amber : white, size: 18),
                                      8.width,
                                      Text(data['label'] ?? "Alamat", 
                                           style: boldTextStyle(color: white, size: 16)),
                                      if (isPrimary)
                                        Text(" (Utama)", style: secondaryTextStyle(color: Colors.white70, size: 12)),
                                    ],
                                  ),
                                  // TITIK TIGA PENGGANTI PENSIL
                                  Icon(Icons.more_vert, color: white, size: 20).onTap(() {
                                    _showOptions(doc);
                                  }),
                                ],
                              ),
                            ),
                            
                            // BODY CARD
                            Container(
                              padding: EdgeInsets.all(16),
                              width: context.width(),
                              decoration: BoxDecoration(
                                color: white,
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                ),
                              ),
                              child: Text(
                                data['fullAddress'] ?? "-",
                                style: primaryTextStyle(size: 14, height: 1.5),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}