import '../utils/LSImages.dart';

class LSWalkThroughModel {
  String? img;
  String? title;
  String? backgroundImg;

  LSWalkThroughModel({this.img, this.title, this.backgroundImg});
}

List lsWalkThroughList = [
  LSWalkThroughModel(
      img: LSWalk1, title: 'Selamat Datang di Luxclean', backgroundImg: LSBgWalk1),
  LSWalkThroughModel(
      img: LSWalk2, title: 'Perawatan Ekslusif Untuk Pakaian Anda', backgroundImg: LSBgWalk2),
  LSWalkThroughModel(
      img: LSWalk4,
      title: 'Atur Pesanan Laundry dalam Genggaman',
      backgroundImg: LSBgWalk3),
  LSWalkThroughModel(
      img: LSWalk3, title: 'Pantau status Laundry Kapan Saja', backgroundImg: LSBgWalk4),
  LSWalkThroughModel(
      img: LSWalk5,
      title: 'Telusuri History Pesanan Anda',
      backgroundImg: LSBgWalk5),
  LSWalkThroughModel(
      img:  LSBgWalk1,
      title: 'Siap Memulai?',
      backgroundImg: LSBgWalk1),
];
