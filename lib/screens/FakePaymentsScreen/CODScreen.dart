import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:laundry_service_app/utils/NumFormat.dart';
import 'package:intl/intl.dart';

class PaymentCODScreen extends StatelessWidget {
  final int totalTagihan;
  PaymentCODScreen({required this.totalTagihan});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Konfirmasi COD"),
        backgroundColor: context.cardColor,
        elevation: 0,
        iconTheme: IconThemeData(color: black),
      ),
      body: Container(
        padding: EdgeInsets.all(24),
        width: context.width(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(30),
              decoration: BoxDecoration(color: LSColorPrimary.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.local_shipping_outlined, size: 80, color: LSColorPrimary),
            ),
            30.height,
            Text("Bayar di Tempat", style: boldTextStyle(size: 22)),
            16.height,
            Text(
              "Anda akan membayar tunai sebesar",
              style: secondaryTextStyle(),
            ),
            8.height,
            Text(
              "Rp ${NumberFormat.decimalPattern('id').format(totalTagihan)}",
              style: boldTextStyle(size: 24, color: Colors.green),
            ),
            8.height,
            Text(
              "kepada kurir saat pakaian dijemput/diantar.",
              textAlign: TextAlign.center,
              style: secondaryTextStyle(),
            ),
            
            Spacer(),
            
            // TOMBOL KONFIRMASI
            AppButton(
              text: "Konfirmasi Pesanan",
              color: LSColorPrimary,
              textColor: white,
              width: context.width(),
              onTap: () {
                finish(context, true); // Sinyal Sukses
              },
            ),
          ],
        ),
      ),
    );
  }
}