import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/kullanici.dart';

/// Oturum açmış kullanıcıyı SharedPreferences ile saklar.
class KullaniciServisi {
  static const String _anahtar = 'aktif_kullanici';

  static Kullanici? aktif;

  static Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();
    final String? metin = prefs.getString(_anahtar);
    aktif = metin == null
        ? null
        : Kullanici.fromJson(jsonDecode(metin) as Map<String, dynamic>);
  }

  static Future<void> kaydet(Kullanici kullanici) async {
    aktif = kullanici;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_anahtar, jsonEncode(kullanici.toJson()));
  }

  static Future<void> cikisYap() async {
    aktif = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_anahtar);
  }
}
