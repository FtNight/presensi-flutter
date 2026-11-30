import 'dart:async';

import 'package:geolocator/geolocator.dart';

class LocationException implements Exception {
  const LocationException(this.message, {this.isServiceDisabled = false, this.isDeniedForever = false});

  final String message;
  final bool isServiceDisabled;
  final bool isDeniedForever;

  @override
  String toString() => message;
}

class LocationService {
  LocationService._();

  static final LocationService instance = LocationService._();

  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
        'Layanan GPS perangkat mati. Aktifkan GPS terlebih dahulu.',
        isServiceDisabled: true,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationException('Izin lokasi ditolak.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'Izin lokasi ditolak permanen. Buka pengaturan aplikasi untuk mengizinkan akses lokasi.',
        isDeniedForever: true,
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } on TimeoutException {
      throw const LocationException(
        'Gagal mendapatkan lokasi tepat waktu. Pastikan sinyal GPS memadai dan coba lagi.',
      );
    } catch (_) {
      throw const LocationException(
        'Terjadi kesalahan saat mengambil koordinat GPS.',
      );
    }
  }
}
