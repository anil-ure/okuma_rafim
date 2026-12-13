import 'package:material_ui/material_ui.dart';

import '../models/kitap.dart';
import '../services/kitap_servisi.dart';
import '../services/raf_servisi.dart';
import '../widgets/bos_durum.dart';
import '../widgets/raf_kitap_karti.dart';

/// Rafım ekranı: rafa eklenen kitaplar, okuma durumları ve ilerlemeleri.
class RafimEkrani extends StatefulWidget {
  const RafimEkrani({super.key});

  @override
  State<RafimEkrani> createState() => _RafimEkraniState();
}

class _RafimEkraniState extends State<RafimEkrani> {
  final RafServisi _raf = RafServisi.ornek;
  final KitapServisi _kitapServisi = KitapServisi();

  Map<int, Kitap> _kitaplar = {};
  bool _yukleniyor = true;
  String? _hataMesaji;

  @override
  void initState() {
    super.initState();
    _raf.addListener(_rafDegisti); // raf değişince ekranı yenile
    _kitaplariYukle();
  }

  @override
  void dispose() {
    _raf.removeListener(_rafDegisti);
    super.dispose();
  }

  void _rafDegisti() {
    if (mounted) setState(() {});
  }

  Future<void> _kitaplariYukle() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });
    try {
      final liste = await _kitapServisi.kitaplariGetir();
      if (!mounted) return;
      setState(() {
        _kitaplar = {for (final k in liste) k.id: k};
        _yukleniyor = false;
      });
    } catch (hata) {
      if (!mounted) return;
      setState(() {
        _hataMesaji = hata.toString().replaceFirst('Exception: ', '');
        _yukleniyor = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rafım')),
      body: _icerik(),
    );
  }

  Widget _icerik() {
    final kayitlar =
        _raf.kayitlar.where((k) => _kitaplar.containsKey(k.kitapId)).toList();

    if (_raf.kayitlar.isEmpty) {
      return const BosDurum(
        ikon: Icons.shelves,
        baslik: 'Rafın henüz boş',
        aciklama:
            'Keşfet sekmesinden bir kitap seçip "Rafıma Ekle" düğmesine bas.',
      );
    }

    if (_yukleniyor) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hataMesaji != null) {
      return BosDurum(
        ikon: Icons.wifi_off,
        baslik: 'Kitap bilgileri alınamadı',
        aciklama: _hataMesaji!,
        eylem: ElevatedButton.icon(
          onPressed: _kitaplariYukle,
          icon: const Icon(Icons.refresh),
          label: const Text('Tekrar dene'),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: kayitlar.length,
      itemBuilder: (context, index) {
        final kayit = kayitlar[index];
        return RafKitapKarti(
          key: ValueKey(kayit.kitapId),
          kitap: _kitaplar[kayit.kitapId]!,
          kayit: kayit,
        );
      },
    );
  }
}
