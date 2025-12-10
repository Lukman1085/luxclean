import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/model/VoucherModel.dart'; // Import Model Voucher
import 'package:laundry_service_app/utils/LSColors.dart'; // Import Warna

class MyVoucherScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text("Voucher Saya", style: boldTextStyle(size: 18)),
        backgroundColor: context.cardColor,
        centerTitle: true,
        elevation: 0,
        iconTheme: IconThemeData(color: black),
      ),
      backgroundColor: context.scaffoldBackgroundColor,
      body: user == null 
          ? Center(child: Text("Silakan login"))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .collection('vouchers')
                  .snapshots(),
              builder: (context, snapshot) {
                // 1. Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                // 2. Kosong
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.confirmation_number_outlined, size: 80, color: Colors.grey[300]),
                        16.height,
                        Text("Kamu belum punya voucher", style: secondaryTextStyle(size: 16)),
                      ],
                    ),
                  );
                }

                // 3. Ada Data
                List<VoucherModel> myVouchers = snapshot.data!.docs.map((doc) {
                  return VoucherModel.fromMap(doc.data() as Map<String, dynamic>);
                }).toList();

                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: myVouchers.length,
                  itemBuilder: (context, index) {
                    VoucherModel voucher = myVouchers[index];
                    
                    return Container(
                      margin: EdgeInsets.only(bottom: 16),
                      decoration: boxDecorationRoundedWithShadow(12, backgroundColor: context.cardColor),
                      child: Row(
                        children: [
                          // Bagian Kiri (Potongan Bergerigi ala Tiket)
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: LSColorPrimary.withOpacity(0.1),
                              borderRadius: BorderRadius.horizontal(left: Radius.circular(12)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.percent, color: LSColorPrimary, size: 30),
                                4.height,
                                Text("HEMAT", style: boldTextStyle(color: LSColorPrimary, size: 12)),
                              ],
                            ),
                          ),
                          
                          // Bagian Kanan (Info)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(voucher.title, style: boldTextStyle(size: 16)),
                                  4.height,
                                  Text(voucher.desc, style: secondaryTextStyle(size: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  8.height,
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4)
                                    ),
                                    child: Text("Aktif", style: boldTextStyle(color: Colors.green, size: 10)),
                                  )
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}