import 'package:flutter/material.dart';
import 'package:laundry_service_app/components/PurchaseMoreScreen.dart';
import 'package:nb_utils/nb_utils.dart';

class NotificationsFragment extends StatefulWidget {
  static String tag = '/NotificationsFragment';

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
    await 2.microseconds.delay;
    setStatusBarColor(context.cardColor);
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget('Notifications',
          center: true, showBack: false, color: context.cardColor),
      body: ListView.builder(
          itemBuilder: (_, index) {
            return ListTile(
              leading: Icon(Icons.notifications),
              title: Text('Notification ${index + 1}'),
              subtitle:
                  Text('This is the detail of notification ${index + 1}.'),
            );
          },
          itemCount: 10),
    );
  }
}
