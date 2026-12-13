import 'package:material_ui/material_ui.dart';

import '../models/kitap.dart';
import '../services/kitap_servisi.dart';
import '../widgets/bos_durum.dart';
import '../widgets/kitap_karti.dart';
import 'kitap_detay_ekrani.dart';

/// Keşfet (ana sayfa): kitap listesi, arama ve tür filtresi.
class KesfetEkrani extends StatefulWidget {
  const KesfetEkrani({super.key});

  @override
  State<KesfetEkrani> createState() => _KesfetEkraniState();
}

class _KesfetEkraniState extends State<KesfetEkrani> {
  final KitapServisi _servis = KitapServisi();
  final TextEditingController _aramaKontrolu = TextEditingController();

  List<Kitap> _kitaplar = [];
  bool _yukleniyor = true;
  String? _hataMesaji;
  String _aramaMetni = '';
  String _seciliTur = 'Tümü';

  @override
  void initState() {
    super.initState();
    _kitaplariYukle();
  }

  @override
  void dispose() {
    _aramaKontrolu.dispose();
    super.dispose();
  }

  Future<void> _kitaplariYukle({bool yenile = false}) async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });
    try {
      final kitaplar = await _servis.kitaplariGetir(yenile: yenile);
      if (!mounted) return;
      setState(() {
        _kitaplar = kitaplar;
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

  /// Aramayı kolaylaştırır: harfleri küçültür ve Türkçe karakterleri sadeleştirir.
  /// Böylece "kurk" yazınca da "Kürk Mantolu Madonna" bulunur.
  String _kucult(String metin) {
    const Map<String, String> harfler = {
      'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u',
    };
    String sonuc =
        metin.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
    harfler.forEach((tr, sade) => sonuc = sonuc.replaceAll(tr, sade));
    return sonuc;
  }

  List<String> get _turler => ['Tümü', ...{for (final k in _kitaplar) k.tur}];

  List<Kitap> get _filtrelenmisKitaplar {
    final arama = _kucult(_aramaMetni.trim());
    return _kitaplar.where((kitap) {
      final turUygun = _seciliTur == 'Tümü' || kitap.tur == _seciliTur;
      final aramaUygun = arama.isEmpty ||
          _kucult(kitap.baslik).contains(arama) ||
          _kucult(kitap.yazar).contains(arama);
      return turUygun && aramaUygun;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keşfet')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _aramaKontrolu,
              onChanged: (metin) => setState(() => _aramaMetni = metin),
              decoration: InputDecoration(
                hintText: 'Başlık veya yazar ara',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _aramaMetni.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _aramaKontrolu.clear();
                          setState(() => _aramaMetni = '');
                        },
                      ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _turler.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final tur = _turler[index];
                return ChoiceChip(
                  label: Text(tur),
                  selected: tur == _seciliTur,
                  onSelected: (_) => setState(() => _seciliTur = tur),
                );
              },
            ),
          ),
          Expanded(child: _icerik()),
        ],
      ),
    );
  }

  Widget _icerik() {
    if (_yukleniyor) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Kitaplar yükleniyor...'),
          ],
        ),
      );
    }

    if (_hataMesaji != null) {
      return BosDurum(
        ikon: Icons.wifi_off,
        baslik: 'Bir sorun oluştu',
        aciklama: _hataMesaji!,
        eylem: ElevatedButton.icon(
          onPressed: () => _kitaplariYukle(yenile: true),
          icon: const Icon(Icons.refresh),
          label: const Text('Tekrar dene'),
        ),
      );
    }

    final liste = _filtrelenmisKitaplar;
    if (liste.isEmpty) {
      return const BosDurum(
        ikon: Icons.search_off,
        baslik: 'Sonuç bulunamadı',
        aciklama: 'Farklı bir kelime ya da tür seçerek tekrar dene.',
      );
    }

    return RefreshIndicator(
      onRefresh: () => _kitaplariYukle(yenile: true),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: liste.length,
        itemBuilder: (context, index) {
          final kitap = liste[index];
          return KitapKarti(
            kitap: kitap,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => KitapDetayEkrani(kitap: kitap),
              ),
            ),
          );
        },
      ),
    );
  }
}
