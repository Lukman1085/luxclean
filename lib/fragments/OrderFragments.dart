import 'package:flutter/material.dart';
import 'package:laundry_service_app/components/PurchaseMoreScreen.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/screens/PilihItemScreen.dart';

import '../utils/LSColors.dart';

class OrderFragment extends StatefulWidget {
  static String tag = '/OrderFragment';

  @override
  OrderFragmentState createState() => OrderFragmentState();
}

class OrderFragmentState extends State<OrderFragment> {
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
      appBar: AppBar(
        title: Text('Pilih Item'),
        backgroundColor: context.scaffoldBackgroundColor,
        leading: IconButton(
          icon: IconButton(
              onPressed: () {},
              icon: Icon(Icons.arrow_back),
              color: context.iconColor),
          onPressed: () {
            //
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: context.iconColor),
            onPressed: () {
              //
            },
          )
        ],
      ),
      body: PilihItemScreen(),
    );
  }
}
