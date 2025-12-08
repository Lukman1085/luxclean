import 'package:flutter/material.dart';
import 'package:laundry_service_app/utils/LSColors.dart';
import 'package:nb_utils/nb_utils.dart';

import '../components/LSOrderStatusComponent.dart'; 
import '../components/LSSOfferPackageComponent.dart';
import '../components/LSServiceNearByComponent.dart';
import '../components/LSTopServiceComponent.dart';
import '../components/LSAppBar.dart';
import '../main.dart';
import '../screens/LSNearByScreen.dart';
import '../screens/LSNotificationScreen.dart';
import '../screens/LSOfferAllScreen.dart';

class LSHomeFragment extends StatefulWidget {
  static String tag = '/LSHomeFragment';

  @override
  LSHomeFragmentState createState() => LSHomeFragmentState();
}

class LSHomeFragmentState extends State<LSHomeFragment> {
  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    await 2.microseconds.delay;
    setStatusBarColor(
        appStore.isDarkModeOn ? context.cardColor : LSColorPrimary);
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
        return <Widget>[
          SliverAppBar(
            expandedHeight: 200,
            floating: true,
            forceElevated: innerBoxIsScrolled,
            pinned: true,
            automaticallyImplyLeading: false,
            titleSpacing: 0,
            backgroundColor:
                appStore.isDarkModeOn ? context.cardColor : LSColorPrimary,
            actionsIconTheme: IconThemeData(opacity: 0.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(30),
              ),
            ),
            title: LSAppBar(
              title: 'Halo Amanda',
              showBack: true, // Explicitly show back button
              onBackPressed: () {
                // This will handle back navigation
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              actions: [
                IconButton(
                  onPressed: () {
                    LSNotificationScreen().launch(context);
                  },
                  icon: Icon(Icons.notifications, color: white),
                ),
              ],
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Lokasi Kamu',
                          style: primaryTextStyle(color: white, size: 12))
                      .paddingOnly(left: 16, right: 16, top: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      RichText(
                        text: TextSpan(
                          children: [
                            WidgetSpan(
                              child: Icon(Icons.location_on,
                                      color: white, size: 16)
                                  .paddingOnly(left:10, right: 4),
                            ),
                            TextSpan(
                                text: 'Makassar',
                                style: primaryTextStyle(color: white)),
                          ],
                        ),
                      ),
                     RichText(
                        text: TextSpan(
                          children: [
                            WidgetSpan(
                              child: Icon(
                                Icons.airplanemode_on_outlined,
                                color: white,
                                size: 16,
                              ).paddingRight(6),
                            ),
                            WidgetSpan(
                              child: Padding(
                                padding: EdgeInsets.only(right: 15),
                                child: Text(
                                  'Ubah',
                                  style: primaryTextStyle(color: white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ).paddingAll(5),
                  Container(
                    margin: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(25)),
                        color: context.scaffoldBackgroundColor),
                    child: AppTextField(
                      textFieldType: TextFieldType.NAME,
                      textAlignVertical: TextAlignVertical.center,
                      decoration: InputDecoration(
                        fillColor: white,
                        hintText: 'Cari layanan laundry...',
                        border: InputBorder.none,
                        prefixIcon: Icon(Icons.search, color: grey),
                        contentPadding: EdgeInsets.only(
                            left: 24.0, bottom: 8.0, right: 24.0),
                      ),
                    ),
                    alignment: Alignment.center,
                  ),
                ],
              ).paddingTop(40),
            ),
          )
        ];
      },
      body: Container(
        color: appStore.isDarkModeOn
            ? context.scaffoldBackgroundColor
            : LSColorSecondary.withValues(alpha: 0.55),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              8.height,
              Row(
                children: [
                  Text('Special Package & Offers',
                          style: boldTextStyle(size: 18))
                      .expand(),
                  TextButton(
                      onPressed: () {
                        LSOfferAllScreen().launch(context);
                      },
                      child: Text('View All', style: secondaryTextStyle()))
                ],
              ).paddingOnly(left: 16, right: 16),
              LSSOfferPackageComponent(),
              Text('Pesanan Anda', style: boldTextStyle(size: 18))
                  .paddingOnly(left: 16, top: 16, right: 16, bottom: 8),
              LSOrderStatusComponent(),
              Text('Sentuhan Ahli untuk Setiap Bahan', style: boldTextStyle(size: 18))
                  .paddingOnly(left: 16, top: 16, right: 16, bottom: 8),
              LSTopServiceComponent(),
            ],
          ),
        ),
      ),
    );
  }
}