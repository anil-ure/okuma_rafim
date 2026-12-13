import 'package:material_ui/material_ui.dart';

import '../models/kitap.dart';
import '../services/raf_servisi.dart';
import '../widgets/kitap_kapagi.dart';

/// Seçilen kitabın ayrıntıları. Kitap nesnesi Keşfet ekranından
/// Navigator.push ile gönderilir, geri dönüş Navigator.pop (geri tuşu) ile olur.
class KitapDetayEkrani extends StatefulWidget {
  final Kitap kitap;

  const KitapDetayEkrani({super.key, required this.kitap});

  @override
  State<KitapDetayEkrani> createState() => _KitapDetayEkraniState();
}

class _KitapDetayEkraniState extends State<KitapDetayEkrani> {
  final RafServisi _raf = RafServisi.ornek;

  Future<void> _rafDurumunuDegistir() async {
    final kitap = widget.kitap;
    final bool raftaydi = _raf.raftaMi(kitap.id);
    if (raftaydi) {
      await _raf.cikar(kitap.id);
    } else {
      await _raf.ekle(kitap.id);
    }
    if (!mounted) return;
    setState(() {}); // düğmenin yazısı ve rengi anında değişsin
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(raftaydi
            ? '"${kitap.baslik}" rafından çıkarıldı.'
            : '"${kitap.baslik}" rafına eklendi.'),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final kitap = widget.kitap;
    final bool rafta = _raf.raftaMi(kitap.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(kitap.baslik, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Hero(
              tag: 'kapak-${kitap.id}',
              child: KitapKapagi(kitap: kitap, genislik: 150),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            kitap.baslik,
            textAlign: TextAlign.center,
            style: tema.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(kitap.yazar,
              textAlign: TextAlign.center, style: tema.textTheme.titleMedium),
          const SizedBox(height: 20),
          Row(
            children: [
              _BilgiKutusu(
                  ikon: Icons.local_offer_outlined,
                  etiket: 'Tür',
                  deger: kitap.tur),
              _BilgiKutusu(
                  ikon: Icons.description_outlined,
                  etiket: 'Sayfa',
                  deger: '${kitap.sayfaSayisi}'),
              _BilgiKutusu(
                  ikon: Icons.event_outlined,
                  etiket: 'Yıl',
                  deger: kitap.yil > 0 ? '${kitap.yil}' : '-'),
            ],
          ),
          const SizedBox(height: 24),
          Text('Hakkında',
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(kitap.aciklama,
              style: tema.textTheme.bodyLarge?.copyWith(height: 1.5)),
          const SizedBox(height: 28),
          rafta
              ? OutlinedButton.icon(
                  onPressed: _rafDurumunuDegistir,
                  icon: const Icon(Icons.bookmark_remove_outlined),
                  label: const Text('Raftan Çıkar'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                )
              : ElevatedButton.icon(
                  onPressed: _rafDurumunuDegistir,
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('Rafıma Ekle'),
                ),
        ],
      ),
    );
  }
}

class _BilgiKutusu extends StatelessWidget {
  final IconData ikon;
  final String etiket;
  final String deger;

  const _BilgiKutusu(
      {required this.ikon, required this.etiket, required this.deger});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Icon(ikon, color: tema.colorScheme.secondary),
          const SizedBox(height: 4),
          Text(etiket, style: tema.textTheme.bodySmall),
          Text(deger,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
