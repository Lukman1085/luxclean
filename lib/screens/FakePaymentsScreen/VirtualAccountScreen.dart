import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:laundry_service_app/utils/NumFormat.dart';
import 'package:intl/intl.dart';

class PaymentVAScreen extends StatelessWidget {
  final int totalTagihan;
  PaymentVAScreen({required this.totalTagihan});

  @override
  Widget build(BuildContext context) {
    // Generate nomor VA acak biar terlihat real
    String vaNumber = "8800${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}";

    return Scaffold(
      appBar: AppBar(
        title: Text("Virtual Account"),
        backgroundColor: context.cardColor,
        elevation: 0,
        iconTheme: IconThemeData(color: black),
      ),
      body: Container(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Lakukan transfer ke nomor Virtual Account berikut:", style: secondaryTextStyle()),
            20.height,
            
            // Kartu VA
            Container(
              padding: EdgeInsets.all(16),
              decoration: boxDecorationRoundedWithShadow(8, backgroundColor: context.cardColor),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Bank BCA / Mandiri / BRI", style: boldTextStyle(size: 14)),
                      8.height,
                      Text(vaNumber, style: boldTextStyle(size: 22, color: LSColorPrimary, letterSpacing: 1.5)),
                    ],
                  ),
                  Icon(Icons.copy, color: Colors.grey).onTap((){
                    toast("Nomor VA Disalin");
                  })
                ],
              ),
            ),
            
            30.height,
            Center(
              child: Column(
                children: [
                  Text("Total Tagihan", style: secondaryTextStyle()),
                  Text(
                    "Rp ${NumberFormat.decimalPattern('id').format(totalTagihan)}",
                    style: boldTextStyle(size: 24, color: LSColorPrimary),
                  ),
                ],
              ),
            ),
            
            Spacer(),
            
            // TOMBOL SIMULASI SUKSES
            AppButton(
              text: "Simulasi: Saya Sudah Transfer",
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