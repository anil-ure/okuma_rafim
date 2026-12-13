import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/raf_kaydi.dart';

/// Rafı yönetir ve SharedPreferences ile telefona kaydeder.
/// Uygulama kapatılıp açıldığında raf bilgisi korunur.
/// ChangeNotifier: raf değişince dinleyen ekranlara haber verir.
class RafServisi extends ChangeNotifier {
  RafServisi._();
  static final RafServisi ornek = RafServisi._();

  static const String _idAnahtari = 'raf_kitap_idleri';
  static const String _bilgiAnahtari = 'raf_kitap_bilgileri';

  final Map<int, RafKaydi> _kayitlar = {};

  /// Uygulama açılırken kayıtlı rafı okur.
  Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> idler = prefs.getStringList(_idAnahtari) ?? [];
    final String? bilgiMetni = prefs.getString(_bilgiAnahtari);
    final Map<String, dynamic> bilgiler = bilgiMetni == null
        ? {}
        : jsonDecode(bilgiMetni) as Map<String, dynamic>;

    _kayitlar.clear();
    for (final idMetni in idler) {
      final int? id = int.tryParse(idMetni);
      if (id == null) continue;
      final bilgi = bilgiler[idMetni];
      _kayitlar[id] = bilgi is Map<String, dynamic>
          ? RafKaydi.fromJson(id, bilgi)
          : RafKaydi(kitapId: id);
    }
    notifyListeners();
  }

  bool raftaMi(int kitapId) => _kayitlar.containsKey(kitapId);

  RafKaydi? kayit(int kitapId) => _kayitlar[kitapId];

  List<RafKaydi> get kayitlar => _kayitlar.values.toList();

  int get okunanKitapSayisi =>
      _kayitlar.values.where((k) => k.durum == OkumaDurumu.okundu).length;

  /// Bu ay "Okundu" olarak işaretlenen kitap sayısı (aylık hedef göstergesi).
  int get buAyOkunanSayisi {
    final simdi = DateTime.now();
    return _kayitlar.values.where((k) {
      final t = k.bitisTarihi;
      return k.durum == OkumaDurumu.okundu &&
          t != null &&
          t.year == simdi.year &&
          t.month == simdi.month;
    }).length;
  }

  /// Durum "Okundu" olunca bitiş tarihini yazar, değilse siler.
  void _bitisTarihiniAyarla(RafKaydi kayit) {
    if (kayit.durum == OkumaDurumu.okundu) {
      kayit.bitisTarihi ??= DateTime.now();
    } else {
      kayit.bitisTarihi = null;
    }
  }

  Future<void> ekle(int kitapId) async {
    _kayitlar.putIfAbsent(kitapId, () => RafKaydi(kitapId: kitapId));
    await _kaydet();
  }

  Future<void> cikar(int kitapId) async {
    _kayitlar.remove(kitapId);
    await _kaydet();
  }

  /// Durumu değiştirir. "Okundu" seçilirse ilerleme tam sayfa olur.
  Future<void> durumGuncelle(int kitapId, OkumaDurumu durum, int toplamSayfa) async {
    final kayit = _kayitlar[kitapId];
    if (kayit == null) return;
    kayit.durum = durum;
    if (durum == OkumaDurumu.okundu) kayit.okunanSayfa = toplamSayfa;
    if (durum == OkumaDurumu.okunacak) kayit.okunanSayfa = 0;
    _bitisTarihiniAyarla(kayit);
    await _kaydet();
  }

  /// Okunan sayfayı günceller ve durumu kendiliğinden ayarlar.
  Future<void> sayfaGuncelle(int kitapId, int sayfa, int toplamSayfa) async {
    final kayit = _kayitlar[kitapId];
    if (kayit == null) return;
    kayit.okunanSayfa = sayfa.clamp(0, toplamSayfa);
    if (kayit.okunanSayfa >= toplamSayfa) {
      kayit.durum = OkumaDurumu.okundu;
    } else if (kayit.okunanSayfa > 0) {
      kayit.durum = OkumaDurumu.okunuyor;
    } else {
      kayit.durum = OkumaDurumu.okunacak;
    }
    _bitisTarihiniAyarla(kayit);
    await _kaydet();
  }

  Future<void> _kaydet() async {
    notifyListeners(); // önce ekranı güncelle, sonra diske yaz
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _idAnahtari, _kayitlar.keys.map((id) => id.toString()).toList());
    await prefs.setString(
      _bilgiAnahtari,
      jsonEncode(_kayitlar
          .map((id, kayit) => MapEntry(id.toString(), kayit.toJson()))),
    );
  }
}
