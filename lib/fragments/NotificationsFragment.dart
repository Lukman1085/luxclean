import 'package:flutter/material.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:nb_utils/nb_utils.dart'; // Pastikan import ini ada

class NotificationsFragment extends StatefulWidget {
  static String tag = '/NotificationsFragment';

  @override
  NotificationsFragmentState createState() => NotificationsFragmentState();
}

class NotificationsFragmentState extends State<NotificationsFragment> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget(
        "Notifikasi",               
        color: LSColorPrimary,    
        textColor: white,         
        showBack: true,         
        elevation: 0,             
        center: true,            
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(8),
        itemCount: 10,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: radius(10)),
            child: ListTile(
              contentPadding: EdgeInsets.all(12),
              leading: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: LSColorPrimary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.notifications, color: LSColorPrimary),
              ),
              title: Text(
                'Notification ${index + 1}',
                style: boldTextStyle(),
              ),
              subtitle: Text(
                'This is the detail of notification ${index + 1}. Status update regarding your laundry.',
                style: secondaryTextStyle(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () {
                // Aksi kalau notifikasi diklik
              },
            ),
          );
        },
      ),
    );
  }
}