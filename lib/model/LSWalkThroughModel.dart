import 'package:laundry_service_app/utils/LSContstants.dart';

import '../utils/LSImages.dart';

class LSWalkThroughModel {
  String? img;
  String? title;
  String? subTitle;

  LSWalkThroughModel({this.img, this.title, this.subTitle});
}

List lsWalkThroughList = [
  LSWalkThroughModel(
      img: LSIntro1, 
      title: 'Selamat Datang di Luxclean', 
      subTitle: lsWalkSubTitle1),
  LSWalkThroughModel(
      img: LSIntro2, 
      title: 'Perawatan Ekslusif Untuk Pakaian Anda', 
      subTitle: lsWalkSubTitle2),
  LSWalkThroughModel(
      img: LSIntro3,
      title: 'Atur Pesanan Laundry dalam Genggaman',
      subTitle: lsWalkSubTitle3),
  LSWalkThroughModel(
      img: LSIntro4, 
      title: 'Pantau status Laundry Kapan Saja',
      subTitle: lsWalkSubTitle4),
  LSWalkThroughModel(
      img: LSIntro5,
      title: 'Telusuri History Pesanan Anda',
      subTitle: lsWalkSubTitle5),
  LSWalkThroughModel(
      img:  LSBgWalk1,
      title: 'Siap Memulai?',
      subTitle: lsWalkSubTitle6),
];
