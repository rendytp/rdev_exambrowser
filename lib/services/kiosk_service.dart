import 'package:flutter/services.dart';

/// Jembatan ke kode native Android (lihat android_native/MainActivity.kt).
class KioskService {
  static const _ch = MethodChannel('examguard/kiosk');

  /// Pin layar (screen pinning) agar siswa tidak mudah keluar aplikasi.
  static Future<void> lock() => _safe(() => _ch.invokeMethod('lockTask'));
  static Future<void> unlock() => _safe(() => _ch.invokeMethod('unlockTask'));

  /// Blokir screenshot & perekaman layar (FLAG_SECURE).
  static Future<void> secure(bool on) => _safe(() => _ch.invokeMethod('secure', on));

  /// true bila ada headset kabel / Bluetooth / USB audio yang terhubung.
  static Future<bool> headsetConnected() async {
    try {
      return (await _ch.invokeMethod<bool>('headsetConnected')) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _safe(Future<void> Function() f) async {
    try {
      await f();
    } catch (_) {}
  }
}
