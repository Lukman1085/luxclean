import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import '../utils/LSColors.dart'; // Pastikan path ini sesuai dengan struktur foldermu

class LSOrderStatusComponent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(16),
      decoration:
          boxDecorationRoundedWithShadow(8, backgroundColor: context.cardColor),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: LSShadowColor, borderRadius: radius(20)),
                  child: Text('Menunggu Penjemputan',
                      style: boldTextStyle(color: LSColorPrimary, size: 12)),
                ),
                16.height,
                // Progress Bar Manual
                Container(
                  height: 6,
                  width: 235,
                  decoration: BoxDecoration(
                      color: iconColorSecondary, borderRadius: radius(10)),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        decoration: BoxDecoration(
                            color: LSColorPrimary, borderRadius: radius(10)),
                      ).expand(flex: 2),
                      Spacer(flex: 8),
                    ],
                  ),
                ),
                8.height,
                Text(
                    'Mohon siapkan pakaian Anda, tim kami akan segera tiba di lokasi.',
                    style: secondaryTextStyle(color: LSColorPrimary)),
              ],
            ),
          ),
          SizedBox(
            width: 80,
            child: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: white.withOpacity(0.3),
                borderRadius: radius(12),
              ),
              child: Image.asset(
                "images/yellow-motorcycle.png",
                height: 70,
                width: 70,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
