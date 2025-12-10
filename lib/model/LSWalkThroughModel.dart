import '../utils/LSImages.dart';

class LSWalkThroughModel {
  String? img;
  String? title;

  LSWalkThroughModel({this.img, this.title});
}

List lsWalkThroughList = [
  LSWalkThroughModel(
      img: LSIntro1, title: 'Selamat Datang di Luxclean'),
  LSWalkThroughModel(
      img: LSIntro2, title: 'Perawatan Ekslusif Untuk Pakaian Anda'),
  LSWalkThroughModel(
      img: LSIntro3,
      title: 'Atur Pesanan Laundry dalam Genggaman'),
  LSWalkThroughModel(
      img: LSIntro4, title: 'Pantau status Laundry Kapan Saja'),
  LSWalkThroughModel(
      img: LSIntro5,
      title: 'Telusuri History Pesanan Anda'),
  LSWalkThroughModel(
      img:  LSBgWalk1,
      title: 'Siap Memulai?'),
];
