//region imports
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Import Core
import 'package:laundry_service_app/store/OrderStore.dart';
import 'firebase_options.dart'; // Import file yang barusan dibuat otomatis
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:laundry_service_app/screens/WalkThroughScreen.dart';
import 'package:laundry_service_app/store/AppStore.dart';
import 'package:laundry_service_app/utils/AppTheme.dart';
import 'package:laundry_service_app/utils/LSContstants.dart';
import 'package:laundry_service_app/utils/LSWidgets.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:laundry_service_app/screens/OnBoardingScreen.dart';
import 'package:laundry_service_app/utils/LocalNotificationService.dart';

AppStore appStore = AppStore();

int currentIndex = 0;
final OrderStore orderStore = OrderStore();
void main() async {
  //region Entry Point
  WidgetsFlutterBinding.ensureInitialized();
  await initialize(aLocaleLanguageList: languageList());

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await LocalNotificationService().init();

  appStore.toggleDarkMode(value: getBoolAsync(isDarkModeOnPref));
  await initializeDateFormatting('id_ID', null);

  defaultRadius = 10;
  defaultToastGravityGlobal = ToastGravity.BOTTOM;

  runApp(MyApp());
  //endregion
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: '$appName${!isMobile ? ' ${platformName()}' : ''}',
        home: FirebaseAuth.instance.currentUser != null
            ? OnBoardingScreen()
            : WalkThroughScreen(),
        theme: !appStore.isDarkModeOn
            ? AppThemeData.lightTheme
            : AppThemeData.darkTheme,
        navigatorKey: navigatorKey,
        scrollBehavior: SBehavior(),
        supportedLocales: LanguageDataModel.languageLocales(),
        localeResolutionCallback: (locale, supportedLocales) => locale,
      ),
    );
  }
}
