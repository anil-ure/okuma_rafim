import 'package:material_ui/material_ui.dart';

import '../models/kitap.dart';
import '../theme/uygulama_temasi.dart';

/// Kitap kapağı. JSON'da kapak adresi varsa resmi gösterir,
/// yoksa (veya resim yüklenemezse) türe göre renklenen bir kapak çizer.
class KitapKapagi extends StatelessWidget {
  final Kitap kitap;
  final double genislik;

  const KitapKapagi({super.key, required this.kitap, this.genislik = 70});

  static const Map<String, List<Color>> _turRenkleri = {
    'Roman': [Color(0xFF13214A), Color(0xFF2E4A8B)],
    'Klasik': [Color(0xFF4A2C13), Color(0xFF8B5A2E)],
    'Bilim Kurgu': [Color(0xFF0E3B43), Color(0xFF1F7A8C)],
    'Fantastik': [Color(0xFF3B1347), Color(0xFF7A2E8B)],
    'Polisiye': [Color(0xFF262626), Color(0xFF5A5A5A)],
  };

  @override
  Widget build(BuildContext context) {
    final double yukseklik = genislik * 1.5;
    final List<Color> renkler = _turRenkleri[kitap.tur] ??
        const [UygulamaTemasi.geceMavisi, UygulamaTemasi.derinLacivert];

    final Widget cizilmisKapak = Container(
      width: genislik,
      height: yukseklik,
      padding: EdgeInsets.all(genislik * 0.08),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: renkler,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: UygulamaTemasi.altin, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book,
              color: UygulamaTemasi.altin, size: genislik * 0.3),
          SizedBox(height: genislik * 0.06),
          Text(
            kitap.baslik,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: UygulamaTemasi.krem,
              fontSize: genislik * 0.13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );

    if (kitap.kapakUrl.isEmpty) return cizilmisKapak;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        kitap.kapakUrl,
        width: genislik,
        height: yukseklik,
        fit: BoxFit.cover,
        errorBuilder: (context, hata, iz) => cizilmisKapak,
      ),
    );
  }
}
