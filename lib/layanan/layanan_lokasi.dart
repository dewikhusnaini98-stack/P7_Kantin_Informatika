
import 'package:geolocator/geolocator.dart';

class GagalLokasi implements Exception {
  const GagalLokasi(this.pesan);

  final String pesan;
}

Future<Position> ambilPosisi() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const GagalLokasi('Lokasi HP mati. Nyalakan dulu.');
  }

  var izin = await Geolocator.checkPermission();

  if (izin == LocationPermission.denied) {
    izin = await Geolocator.requestPermission();
  }

  if (izin == LocationPermission.denied) {
    throw const GagalLokasi('Izin lokasi ditolak.');
  }

  if (izin == LocationPermission.deniedForever) {
    throw const GagalLokasi('Izin ditolak permanen. Buka Pengaturan.');
  }

  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
    ),
  );
}


const latKantin = -8.062013;
const lngKantin = 112.564700;
const batasAntarMeter = 1000;

String cekJangkauan(Position p) {
  final jarak = Geolocator.distanceBetween(
    p.latitude,
    p.longitude,
    latKantin,
    lngKantin,
  );

  if (jarak > batasAntarMeter) {
    return 'Di luar jangkauan antar '
        '(${(jarak / 1000).toStringAsFixed(1)} km).';
  }

  return 'Anda ${jarak.round()} m dari kantin. Bisa diantar.';
}
