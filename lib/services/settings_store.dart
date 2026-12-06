import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan pengaturan sederhana (URL terakhir, PIN pengawas, opsi ujian).
class SettingsStore {
  static const _kUrl = 'last_url';
  static const _kPin = 'admin_pin';
  static const _kLockDomain = 'lock_domain';
  static const _kBlockHeadset = 'block_headset';
  static const _kMaxViolations = 'max_violations';
  static const _kAllowLeave = 'allow_leave';

  static Future<SharedPreferences> get _p => SharedPreferences.getInstance();

  static Future<String> getUrl() async => (await _p).getString(_kUrl) ?? '';
  static Future<void> setUrl(String v) async => (await _p).setString(_kUrl, v);

  /// PIN pengawas untuk keluar dari ujian. Default 1234, WAJIB diganti.
  static Future<String> getPin() async => (await _p).getString(_kPin) ?? '1234';
  static Future<void> setPin(String v) async => (await _p).setString(_kPin, v);

  static Future<bool> getLockDomain() async => (await _p).getBool(_kLockDomain) ?? true;
  static Future<void> setLockDomain(bool v) async => (await _p).setBool(_kLockDomain, v);

  static Future<bool> getBlockHeadset() async => (await _p).getBool(_kBlockHeadset) ?? true;
  static Future<void> setBlockHeadset(bool v) async => (await _p).setBool(_kBlockHeadset, v);

  /// true = siswa boleh keluar dari aplikasi (tanpa kunci layar, tanpa hitung pelanggaran, tanpa PIN).
  static Future<bool> getAllowLeave() async => (await _p).getBool(_kAllowLeave) ?? true;
  static Future<void> setAllowLeave(bool v) async => (await _p).setBool(_kAllowLeave, v);

  static Future<int> getMaxViolations() async => (await _p).getInt(_kMaxViolations) ?? 3;
  static Future<void> setMaxViolations(int v) async => (await _p).setInt(_kMaxViolations, v);
}