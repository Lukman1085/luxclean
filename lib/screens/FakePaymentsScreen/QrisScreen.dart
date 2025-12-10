import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:laundry_service_app/utils/NumFormat.dart';
import 'package:intl/intl.dart';

class PaymentQRISScreen extends StatefulWidget {
  final int totalTagihan;
  PaymentQRISScreen({required this.totalTagihan});

  @override
  _PaymentQRISScreenState createState() => _PaymentQRISScreenState();
}

class _PaymentQRISScreenState extends State<PaymentQRISScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Pembayaran QRIS"),
        backgroundColor: context.cardColor,
        elevation: 0,
        iconTheme: IconThemeData(color: black),
      ),
      body: Container(
        width: context.width(),
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Scan QR Code di bawah ini", style: secondaryTextStyle()),
            20.height,
            
            // Kotak QR Code
            Container(
              padding: EdgeInsets.all(20),
              decoration: boxDecorationRoundedWithShadow(12, backgroundColor: white),
              child: Column(
                children: [
                  Icon(Icons.qr_code_2, size: 200, color: Colors.black),
                  10.height,
                  Text("NMID: ID123456789", style: boldTextStyle()),
                  Text("Laundree Merchant", style: secondaryTextStyle()),
                ],
              ),
            ),
            
            30.height,
            Text("Total Pembayaran", style: secondaryTextStyle()),
            Text(
              "Rp ${NumberFormat.decimalPattern('id').format(widget.totalTagihan)}",
              style: boldTextStyle(size: 24, color: LSColorPrimary),
            ),
            
            Spacer(),
            
            // TOMBOL SIMULASI SUKSES
            AppButton(
              text: "Simulasi: Pembayaran Berhasil",
              color: Colors.green,
              textColor: white,
              width: context.width(),
              onTap: () {
                // Kirim sinyal TRUE (Sukses) ke CheckoutScreen
                finish(context, true); 
              },
            ),
          ],
        ),
      ),
    );
  }
}