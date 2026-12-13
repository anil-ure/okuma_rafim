import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/kitap.dart';

/// Kitap listesini internetteki JSON dosyasından çeker.
class KitapServisi {
  static const String veriAdresi =
      'https://raw.githubusercontent.com/anil-ure/okuma-rafim-veri/refs/heads/main/kitaplar.json';

  // Liste bir kez indirilince bellekte tutulur; Rafım ekranı da buradan kullanır.
  static List<Kitap>? _onbellek;

  Future<List<Kitap>> kitaplariGetir({bool yenile = false}) async {
    if (!yenile && _onbellek != null) return _onbellek!;

    final http.Response cevap;
    try {
      cevap = await http
          .get(Uri.parse(veriAdresi))
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      throw Exception(
          'Sunucuya bağlanılamadı. İnternet bağlantını kontrol edip tekrar dene.');
    }

    if (cevap.statusCode != 200) {
      throw Exception('Kitaplar alınamadı (hata kodu: ${cevap.statusCode}).');
    }

    // utf8.decode: Türkçe karakterlerin bozulmaması için.
    final List<dynamic> liste =
        jsonDecode(utf8.decode(cevap.bodyBytes)) as List<dynamic>;
    final kitaplar = liste
        .map((oge) => Kitap.fromJson(oge as Map<String, dynamic>))
        .toList();
    _onbellek = kitaplar;
    return kitaplar;
  }
}
