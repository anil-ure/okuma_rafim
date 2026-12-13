/// Kayıt formunda girilen kullanıcı bilgileri.
/// Güvenlik için parola telefona KAYDEDİLMEZ.
class Kullanici {
  final String adSoyad;
  final String eposta;
  final int aylikHedef; // ayda okunacak kitap sayısı: 1, 2 veya 4

  const Kullanici({
    required this.adSoyad,
    required this.eposta,
    required this.aylikHedef,
  });

  /// Ad soyadın baş harfleri (profil avatarı için), ör. "Anıl Üre" -> "AÜ".
  String get basHarfler {
    final parcalar = adSoyad.trim().split(RegExp(r'\s+'));
    return parcalar.take(2).map((p) => p[0].toUpperCase()).join();
  }

  String get hedefEtiketi => aylikHedef >= 4 ? 'Ayda 4+ kitap' : 'Ayda $aylikHedef kitap';

  factory Kullanici.fromJson(Map<String, dynamic> json) {
    return Kullanici(
      adSoyad: json['adSoyad'] as String,
      eposta: json['eposta'] as String,
      aylikHedef: (json['aylikHedef'] as int?) ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'adSoyad': adSoyad,
        'eposta': eposta,
        'aylikHedef': aylikHedef,
      };
}
