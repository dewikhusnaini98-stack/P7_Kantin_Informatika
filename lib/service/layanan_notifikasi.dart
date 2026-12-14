import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

Future<String?> siapkanNotifikasi() async {
  final fcm = FirebaseMessaging.instance;

  final izin = await fcm.requestPermission();

  if (izin.authorizationStatus == AuthorizationStatus.denied) {
    debugPrint('Izin notifikasi ditolak');
    return null;
  }

  final token = await fcm.getToken();

  debugPrint('TOKEN FCM: $token');

  return token;
}

final kunciNavigasi = GlobalKey<NavigatorState>();
final kunciSnackbar = GlobalKey<ScaffoldMessengerState>();

void dengarkanNotifikasi() {
  FirebaseMessaging.onMessage.listen((pesan) {
    kunciSnackbar.currentState?.showSnackBar(
      SnackBar(content: Text(pesan.notification?.body ?? '')),
    );
  });

  FirebaseMessaging.onMessageOpenedApp.listen(_bukaPesanan);

  FirebaseMessaging.instance.getInitialMessage().then((pesan) {
    if (pesan != null) {
      _bukaPesanan(pesan);
    }
  });
}

void _bukaPesanan(RemoteMessage pesan) {
  final id = pesan.data['id_pesanan'];

  kunciNavigasi.currentState?.pushNamed('/pesanan', arguments: id);
}
