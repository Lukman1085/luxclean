import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Fungsi untuk mencatat notifikasi ke database
Future<void> sendNotificationToUser({
  required String title,
  required String body,
  required String orderId,
}) async {
  User? user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  try {
    await FirebaseFirestore.instance.collection('notifications').add({
      'userId': user.uid, // Agar notifikasi bersifat privat
      'title': title,
      'body': body,
      'orderId': orderId,
      'isRead': false, // Status awal belum dibaca (PENTING UNTUK BADGE)
      'createdAt': DateTime.now().toIso8601String(),
    });
    print("🔔 Notifikasi dikirim: $title");
  } catch (e) {
    print("Gagal kirim notif: $e");
  }
}
