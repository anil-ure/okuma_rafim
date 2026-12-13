/// Okuma durumu seçenekleri.
enum OkumaDurumu { okunacak, okunuyor, okundu }

extension OkumaDurumuEtiketi on OkumaDurumu {
  String get etiket {
    switch (this) {
      case OkumaDurumu.okunacak:
        return 'Okunacak';
      case OkumaDurumu.okunuyor:
        return 'Okunuyor';
      case OkumaDurumu.okundu:
        return 'Okundu';
    }
  }
}

/// Rafa eklenmiş bir kitabın okuma bilgisi.
class RafKaydi {
  final int kitapId;
  OkumaDurumu durum;
  int okunanSayfa;
  DateTime? bitisTarihi; // "Okundu" olduğu gün (aylık hedef için)

  RafKaydi({
    required this.kitapId,
    this.durum = OkumaDurumu.okunacak,
    this.okunanSayfa = 0,
    this.bitisTarihi,
  });

  factory RafKaydi.fromJson(int kitapId, Map<String, dynamic> json) {
    return RafKaydi(
      kitapId: kitapId,
      durum: OkumaDurumu.values.firstWhere(
        (d) => d.name == json['durum'],
        orElse: () => OkumaDurumu.okunacak,
      ),
      okunanSayfa: (json['okunanSayfa'] as int?) ?? 0,
      bitisTarihi: json['bitisTarihi'] == null
          ? null
          : DateTime.tryParse(json['bitisTarihi'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'durum': durum.name,
        'okunanSayfa': okunanSayfa,
        'bitisTarihi': bitisTarihi?.toIso8601String(),
      };
}
