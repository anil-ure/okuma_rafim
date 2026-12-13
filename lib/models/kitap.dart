/// Bir kitabı temsil eden model sınıfı.
/// JSON verisi fromJson ile bu sınıfa dönüştürülür.
class Kitap {
  final int id;
  final String baslik;
  final String yazar;
  final String tur;
  final int sayfaSayisi;
  final int yil;
  final String kapakUrl;
  final String aciklama;

  const Kitap({
    required this.id,
    required this.baslik,
    required this.yazar,
    required this.tur,
    required this.sayfaSayisi,
    required this.yil,
    required this.kapakUrl,
    required this.aciklama,
  });

  factory Kitap.fromJson(Map<String, dynamic> json) {
    return Kitap(
      id: json['id'] as int,
      baslik: json['baslik'] as String,
      yazar: json['yazar'] as String,
      tur: json['tur'] as String,
      sayfaSayisi: json['sayfaSayisi'] as int,
      yil: (json['yil'] as int?) ?? 0,
      kapakUrl: (json['kapak'] as String?) ?? '',
      aciklama: (json['aciklama'] as String?) ?? '',
    );
  }
}
